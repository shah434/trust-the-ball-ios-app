import CoreMotion
import Observation
import SwiftUI

@Observable
@MainActor
final class TiltState {
    var x: CGFloat = 0
    var y: CGFloat = 0
}

@Observable
@MainActor
final class TrustTheBallStore {
    var mode: AppMode = .classic
    var categoryFilter: PromptCategory? = nil
    var currentPrompt: PromptItem? = nil
    var customQuestion: String = ""

    var idleWord: String = "ASK AWAY."
    var seriesTarget: Int = 1
    var rolls: [Verdict] = []
    var currentVerdict: Verdict? = nil
    var isRolling: Bool = false
    var rollStyle: RollAnimationStyle = .pendulumSlosh
    var showAurora: Bool = false
    var fluidAngle: Double = 0
    var fluidOffsetX: CGFloat = 0
    var fluidEnergy: Double = 0
    var rollWobbleAngle: Double = 0
    var rollWobbleY: CGFloat = 0
    var rollScale: CGFloat = 1.0
    var shellSpinAngle: Double = 0
    var sessionCalls: Int = 0
    let tilt = TiltState()
    @ObservationIgnored private var yesStreak: Int = 0
    var particlesActive: Bool = true
    var gustTrigger: Int = 0
    @ObservationIgnored var reduceMotion: Bool = false

    // Duo & Table Mode hardware states
    var isTableFlat: Bool = false
    var isBackScreenAwake: Bool = false
    var lastAskedWhisper: String? = nil
    var isArmedForUnfold: Bool = false

    let content = ContentEngine()
    let haptics = HapticsEngine()
    let shakeDetector = ShakeDetector()

    @ObservationIgnored private let motionManager = CMMotionManager()
    @ObservationIgnored private let motionQueue: OperationQueue = {
        let q = OperationQueue()
        q.name = "com.trusttheball.motion"
        q.maxConcurrentOperationCount = 1
        q.qualityOfService = .userInteractive
        return q
    }()
    @ObservationIgnored private var rollTask: Task<Void, Never>? = nil
    @ObservationIgnored private var auroraTask: Task<Void, Never>? = nil
    @ObservationIgnored private var backSleepTask: Task<Void, Never>? = nil
    @ObservationIgnored private var idleWatchTask: Task<Void, Never>? = nil
    @ObservationIgnored private var lastInteraction: Date = .now
    @ObservationIgnored private var promptShownAt: Date = .now

    var doneSingle: Bool { rolls.count == 1 && seriesTarget == 1 }
    var doneSeries: Bool { rolls.count == seriesTarget && seriesTarget > 1 }
    var canShare: Bool { currentVerdict != nil }

    var isTiedFinal: Bool {
        let ys = rolls.filter { $0.polarity == .yes }.count
        let ns = rolls.count - ys
        return (seriesTarget == 3 && rolls.count == 2 && ys == 1 && ns == 1) ||
               (seriesTarget == 5 && rolls.count == 4 && ys == 2 && ns == 2)
    }

    func start(hasOpenedBefore: inout Bool, shakeEnabled: Bool, hapticsEnabled: Bool) {
        if hasOpenedBefore {
            idleWord = contextualIdleWord()
        } else {
            idleWord = Bool.random() ? "ASK AWAY." : "LET'S GO."
            hasOpenedBefore = true
        }
        currentPrompt = content.nextPrompt(filter: categoryFilter)
        promptShownAt = .now
        haptics.isEnabled = hapticsEnabled
        shakeDetector.isEnabled = shakeEnabled
        shakeDetector.onShake = { [weak self] in
            guard let self else { return }
            self.triggerRoll(reduceMotion: self.reduceMotion, onRollRecorded: nil)
        }
        startIdleWatch()
        Task { @MainActor [weak self] in
            await self?.content.loadPromptsInBackgroundIfNeeded()
            if let self, self.currentPrompt?.id == "fp1" {
                self.currentPrompt = self.content.nextPrompt(filter: self.categoryFilter)
            }
        }
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(120))
            guard let self else { return }
            self.haptics.prepare()
            self.shakeDetector.start()
            self.startTableFlatMonitor()
        }
    }

    func stop() {
        shakeDetector.stop()
        if motionManager.isDeviceMotionActive {
            motionManager.stopDeviceMotionUpdates()
        }
        rollTask?.cancel()
        auroraTask?.cancel()
        backSleepTask?.cancel()
        idleWatchTask?.cancel()
    }

    func updateSuppression(focused: Bool, settingsOpen: Bool) {
        // Auto-suppress shake in Table Mode (flat on table) to avoid camera-bump wobble false triggers
        shakeDetector.isSuppressed = focused || settingsOpen || isRolling || isTableFlat
        if focused || settingsOpen {
            if motionManager.isDeviceMotionActive {
                motionManager.stopDeviceMotionUpdates()
            }
        } else {
            startTableFlatMonitor()
        }
    }

    func wakeParticles() {
        lastInteraction = .now
        particlesActive = true
    }

    func armForUnfoldReveal() {
        guard !isRolling else { return }
        isArmedForUnfold = true
        idleWord = "HOLDING..."
        haptics.playPress()
        wakeParticles()
    }

    func resetOnDuoClose() {
        rollTask?.cancel()
        auroraTask?.cancel()
        isRolling = false
        isArmedForUnfold = false
        seriesTarget = 1
        rolls = []
        currentVerdict = nil
        lastAskedWhisper = nil
        idleWord = "READY."
        isBackScreenAwake = false
    }

    func wakeBackScreen() {
        isBackScreenAwake = true
        backSleepTask?.cancel()
        backSleepTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(6))
            guard !Task.isCancelled else { return }
            self?.isBackScreenAwake = false
        }
    }

    func switchMode(to next: AppMode) {
        guard mode != next else { return }
        rollTask?.cancel()
        auroraTask?.cancel()
        isRolling = false
        withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) {
            mode = next
        }
        seriesTarget = 1
        rolls = []
        currentVerdict = nil
        lastAskedWhisper = nil
        idleWord = contextualIdleWord()
        haptics.playSelection()
        wakeParticles()
    }

    func advancePrompt(userSkipped: Bool) {
        if userSkipped, let prompt = currentPrompt {
            let elapsed = Date().timeIntervalSince(promptShownAt)
            content.recordPromptSkip(category: prompt.category, quickFlip: elapsed < 1.0)
        }
        rollTask?.cancel()
        auroraTask?.cancel()
        isRolling = false
        seriesTarget = 1
        rolls = []
        currentVerdict = nil
        currentPrompt = content.nextPrompt(filter: categoryFilter)
        promptShownAt = .now
        idleWord = contextualIdleWord()
        haptics.playSelection()
        wakeParticles()
    }

    func triggerRoll(reduceMotion: Bool, chargePower: Double = 0, onRollRecorded: ((Verdict) -> Void)?) {
        guard !isRolling else { return }
        wakeParticles()
        wakeBackScreen()

        if rolls.count >= seriesTarget {
            if mode == .feelingLucky && seriesTarget > 1 {
                currentPrompt = content.nextPrompt(filter: categoryFilter)
                promptShownAt = .now
            }
            seriesTarget = 1
            rolls = []
        }

        let nextIdx = rolls.count + 1
        let wasDeciding = isTiedFinal
        rollStyle = (nextIdx == 3 || nextIdx == 5)
            ? .pendulumSlosh
            : RollAnimationStyle.allCases.randomElement() ?? .pendulumSlosh

        let duration = reduceMotion ? 0.20 : (wasDeciding ? 0.85 : rollStyle.duration)
        auroraTask?.cancel()
        isRolling = true
        showAurora = false
        gustTrigger += 1
        haptics.playRollStart(deciding: wasDeciding || chargePower > 0.35)

        if !reduceMotion {
            let strength = (wasDeciding ? 1.35 : 1.0) * (1.0 + chargePower * 0.55)
            withAnimation(.easeOut(duration: 0.28)) {
                fluidEnergy = min(1.0, 0.92 + chargePower * 0.25)
                fluidAngle += Double.random(in: -140...140) * strength
                fluidOffsetX = CGFloat.random(in: -14...14) * strength
            }
            let dir: Double = Bool.random() ? 1 : -1
            withAnimation(.timingCurve(0.22, 0.85, 0.35, 1.0, duration: duration * 0.88)) {
                shellSpinAngle += dir * Double.random(in: 60...100)
            }
            switch rollStyle {
            case .pendulumSlosh:
                withAnimation(.spring(response: 0.16, dampingFraction: 0.55)) {
                    rollWobbleAngle = 9.0 * dir * min(strength, 1.35)
                    rollWobbleY = -9
                    rollScale = 1.02
                }
            case .deepSubmerge:
                withAnimation(.spring(response: 0.22, dampingFraction: 0.62)) {
                    rollWobbleAngle = -3.5 * dir
                    rollWobbleY = 16
                    rollScale = 0.90
                }
            case .mechanicalDetent:
                withAnimation(.spring(response: 0.11, dampingFraction: 0.52)) {
                    rollWobbleAngle = 12.0 * dir
                    rollWobbleY = 4
                    rollScale = 0.95
                }
            }
        }

        let drawn: Verdict
        if mode == .classic {
            drawn = content.drawAnytimeVerdict(binaryOnly: seriesTarget > 1)
        } else if let prompt = currentPrompt {
            drawn = content.drawPromptVerdict(for: prompt)
        } else {
            drawn = content.drawAnytimeVerdict(binaryOnly: true)
        }

        rollTask = Task { @MainActor [weak self] in
            guard let self else { return }
            if !reduceMotion {
                try? await Task.sleep(for: .seconds(duration * 0.26))
                guard !Task.isCancelled else { return }
                switch self.rollStyle {
                case .pendulumSlosh:
                    withAnimation(.spring(response: 0.20, dampingFraction: 0.58)) {
                        self.rollWobbleAngle = -self.rollWobbleAngle * 0.65
                        self.rollWobbleY = 4
                        self.rollScale = 0.99
                    }
                case .deepSubmerge:
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.56)) {
                        self.rollWobbleAngle = -self.rollWobbleAngle * 0.5
                        self.rollWobbleY = -6
                        self.rollScale = 1.04
                    }
                case .mechanicalDetent:
                    withAnimation(.spring(response: 0.11, dampingFraction: 0.50)) {
                        self.rollWobbleAngle = self.rollWobbleAngle * 0.35
                        self.rollWobbleY = -3
                        self.rollScale = 1.02
                    }
                }

                try? await Task.sleep(for: .seconds(duration * 0.26))
                guard !Task.isCancelled else { return }
                switch self.rollStyle {
                case .pendulumSlosh:
                    withAnimation(.spring(response: 0.22, dampingFraction: 0.68)) {
                        self.rollWobbleAngle = -self.rollWobbleAngle * 0.42
                        self.rollWobbleY = -2
                        self.rollScale = 1.0
                    }
                case .deepSubmerge:
                    withAnimation(.spring(response: 0.22, dampingFraction: 0.66)) {
                        self.rollWobbleAngle = 0
                        self.rollWobbleY = 2
                        self.rollScale = 0.99
                    }
                case .mechanicalDetent:
                    withAnimation(.spring(response: 0.11, dampingFraction: 0.54)) {
                        self.rollWobbleAngle = self.rollWobbleAngle * 1.7
                        self.rollWobbleY = 1
                        self.rollScale = 0.98
                    }
                }

                try? await Task.sleep(for: .seconds(duration * 0.26))
                guard !Task.isCancelled else { return }
            } else {
                try? await Task.sleep(for: .seconds(duration * 0.78))
                guard !Task.isCancelled else { return }
            }

            withAnimation(.spring(response: 0.30, dampingFraction: 0.74)) {
                self.rollWobbleAngle = 0
                self.rollWobbleY = 0
                self.rollScale = 1.0
            }

            self.rolls.append(drawn)
            self.currentVerdict = drawn
            self.sessionCalls += 1
            self.idleWord = self.contextualIdleWord()
            onRollRecorded?(drawn)

            let q = self.mode == .classic
                ? self.customQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
                : (self.currentPrompt?.question ?? "")
            self.lastAskedWhisper = q.isEmpty ? nil : "“\(q)”"

            if self.mode == .feelingLucky, let prompt = self.currentPrompt {
                self.content.recordPromptRoll(category: prompt.category, isSeriesOrShare: self.seriesTarget > 1)
            }

            self.yesStreak = (drawn.polarity == .yes) ? (self.yesStreak + 1) : 0
            let isSeriesComplete = self.rolls.count == self.seriesTarget && self.seriesTarget > 1
            let askedQuestion = !q.isEmpty
            let shouldAurora = isSeriesComplete || wasDeciding || chargePower > 0.45 || self.yesStreak >= 3 || askedQuestion
            withAnimation(.easeIn(duration: 0.28)) {
                self.showAurora = shouldAurora
            }
            self.haptics.playReveal(isWinBurst: shouldAurora)
            self.isRolling = false

            withAnimation(.spring(response: 0.9, dampingFraction: 0.65)) {
                self.fluidOffsetX = 0
                self.fluidEnergy = 0.0
            }

            if shouldAurora {
                self.auroraTask?.cancel()
                self.auroraTask = Task { @MainActor [weak self] in
                    try? await Task.sleep(for: .seconds(1.5))
                    guard let self, !Task.isCancelled else { return }
                    withAnimation(.easeOut(duration: 0.4)) { self.showAurora = false }
                }
            }
        }
    }

    private func startTableFlatMonitor() {
        guard motionManager.isDeviceMotionAvailable, !motionManager.isDeviceMotionActive else { return }
        motionManager.deviceMotionUpdateInterval = 1.0 / 30.0
        var lastSentX: CGFloat = 0
        var lastSentY: CGFloat = 0
        var lastSentFlat: Bool = false
        motionManager.startDeviceMotionUpdates(to: motionQueue) { [weak self] motion, _ in
            guard let self, let g = motion?.gravity else { return }
            let flatFaceDown = g.z > 0.78
            let targetX = CGFloat(min(max(g.x, -0.45), 0.45) / 0.45)
            let targetY = CGFloat(min(max(g.y + 0.55, -0.45), 0.45) / 0.45)
            guard flatFaceDown != lastSentFlat
                || abs(targetX - lastSentX) > 0.015
                || abs(targetY - lastSentY) > 0.015 else {
                return
            }
            lastSentFlat = flatFaceDown
            lastSentX = targetX
            lastSentY = targetY
            Task { @MainActor [weak self] in
                guard let self else { return }
                if self.isTableFlat != flatFaceDown {
                    self.isTableFlat = flatFaceDown
                    if flatFaceDown {
                        self.isBackScreenAwake = true
                    }
                }
                // Low-pass filtered tilt isolated in TiltState so root ContentView never re-renders at 30Hz
                let nextX = self.tilt.x * 0.82 + targetX * 0.18
                let nextY = self.tilt.y * 0.82 + targetY * 0.18
                if abs(nextX - self.tilt.x) > 0.006 { self.tilt.x = nextX }
                if abs(nextY - self.tilt.y) > 0.006 { self.tilt.y = nextY }
            }
        }
    }

    private func contextualIdleWord() -> String {
        let hour = Calendar.current.component(.hour, from: .now)
        if hour >= 23 || hour < 4 {
            return "LATE NIGHT."
        }
        if sessionCalls >= 4 {
            return "TRUST IT."
        }
        if sessionCalls >= 2 {
            return "ONE MORE."
        }
        return "READY."
    }

    private func startIdleWatch() {
        idleWatchTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2))
                guard let self else { return }
                if Date().timeIntervalSince(self.lastInteraction) > 15 {
                    self.particlesActive = false
                }
            }
        }
    }
}
