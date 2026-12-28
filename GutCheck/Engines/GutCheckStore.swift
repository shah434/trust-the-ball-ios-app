import CoreMotion
import SwiftUI

@MainActor
final class GutCheckStore: ObservableObject {
    @Published var mode: AppMode = .classic
    @Published var categoryFilter: PromptCategory? = nil
    @Published var currentPrompt: PromptItem? = nil
    @Published var customQuestion: String = ""

    @Published var idleWord: String = "ASK AWAY."
    @Published var seriesTarget: Int = 1
    @Published var rolls: [Verdict] = []
    @Published var currentVerdict: Verdict? = nil
    @Published var isRolling: Bool = false
    @Published var rollStyle: RollAnimationStyle = .pendulumSlosh
    @Published var showAurora: Bool = false
    @Published var fluidAngle: Double = 0
    @Published var fluidOffsetX: CGFloat = 0
    @Published var fluidEnergy: Double = 0
    @Published var sessionCalls: Int = 0
    @Published var particlesActive: Bool = true
    @Published var gustTrigger: Int = 0

    // Duo & Table Mode hardware states
    @Published var isTableFlat: Bool = false
    @Published var isBackScreenAwake: Bool = false
    @Published var lastAskedWhisper: String? = nil

    let content = ContentEngine()
    let haptics = HapticsEngine()
    let shakeDetector = ShakeDetector()

    private let motionManager = CMMotionManager()
    private var rollTask: Task<Void, Never>? = nil
    private var backSleepTask: Task<Void, Never>? = nil
    private var idleWatchTask: Task<Void, Never>? = nil
    private var lastInteraction: Date = .now
    private var promptShownAt: Date = .now

    var doneSingle: Bool { rolls.count == 1 && seriesTarget == 1 }
    var doneSeries: Bool { rolls.count == seriesTarget && seriesTarget > 1 }
    var canShare: Bool { doneSingle || doneSeries }

    var isTiedFinal: Bool {
        let ys = rolls.filter { $0.polarity == .yes }.count
        let ns = rolls.count - ys
        return (seriesTarget == 3 && rolls.count == 2 && ys == 1 && ns == 1) ||
               (seriesTarget == 5 && rolls.count == 4 && ys == 2 && ns == 2)
    }

    func start(hasOpenedBefore: inout Bool, shakeEnabled: Bool, hapticsEnabled: Bool) {
        if hasOpenedBefore {
            idleWord = "READY."
        } else {
            idleWord = Bool.random() ? "ASK AWAY." : "LET'S GO."
            hasOpenedBefore = true
        }
        currentPrompt = content.nextPrompt(filter: categoryFilter)
        promptShownAt = .now
        haptics.isEnabled = hapticsEnabled
        shakeDetector.isEnabled = shakeEnabled
        shakeDetector.onShake = { [weak self] in
            self?.triggerRoll(reduceMotion: UIAccessibility.isReduceMotionEnabled, onRollRecorded: nil)
        }
        shakeDetector.start()
        startTableFlatMonitor()
        startIdleWatch()
    }

    func stop() {
        shakeDetector.stop()
        if motionManager.isDeviceMotionActive {
            motionManager.stopDeviceMotionUpdates()
        }
        rollTask?.cancel()
        backSleepTask?.cancel()
        idleWatchTask?.cancel()
    }

    func updateSuppression(focused: Bool, settingsOpen: Bool) {
        // Auto-suppress shake in Table Mode (flat on table) to avoid camera-bump wobble false triggers
        shakeDetector.isSuppressed = focused || settingsOpen || isRolling || isTableFlat
    }

    func wakeParticles() {
        lastInteraction = .now
        particlesActive = true
    }

    func wakeBackScreen() {
        isBackScreenAwake = true
        backSleepTask?.cancel()
        backSleepTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 6_000_000_000)
            guard !Task.isCancelled else { return }
            self?.isBackScreenAwake = false
        }
    }

    func switchMode(to next: AppMode) {
        guard mode != next else { return }
        rollTask?.cancel()
        isRolling = false
        withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) {
            mode = next
        }
        seriesTarget = 1
        rolls = []
        currentVerdict = nil
        lastAskedWhisper = nil
        haptics.playSelection()
        wakeParticles()
    }

    func advancePrompt(userSkipped: Bool) {
        if userSkipped, let prompt = currentPrompt {
            let elapsed = Date().timeIntervalSince(promptShownAt)
            content.recordPromptSkip(category: prompt.category, quickFlip: elapsed < 1.0)
        }
        rollTask?.cancel()
        isRolling = false
        seriesTarget = 1
        rolls = []
        currentVerdict = nil
        currentPrompt = content.nextPrompt(filter: categoryFilter)
        promptShownAt = .now
        haptics.playSelection()
        wakeParticles()
    }

    func triggerRoll(reduceMotion: Bool, onRollRecorded: ((Verdict) -> Void)?) {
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
        isRolling = true
        showAurora = false
        gustTrigger += 1
        haptics.playRollStart(deciding: wasDeciding)

        if !reduceMotion {
            let strength = wasDeciding ? 1.35 : 1.0
            withAnimation(.easeOut(duration: 0.28)) {
                fluidEnergy = 0.92
                fluidAngle += Double.random(in: -140...140) * strength
                fluidOffsetX = CGFloat.random(in: -14...14) * strength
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
            let revealDelay = UInt64(duration * 0.78 * 1_000_000_000)
            try? await Task.sleep(nanoseconds: revealDelay)
            guard !Task.isCancelled else { return }

            self.rolls.append(drawn)
            self.currentVerdict = drawn
            self.sessionCalls += 1
            onRollRecorded?(drawn)

            let q = self.mode == .classic
                ? self.customQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
                : (self.currentPrompt?.question ?? "")
            self.lastAskedWhisper = q.isEmpty ? nil : "“\(q)”"

            if self.mode == .feelingLucky, let prompt = self.currentPrompt {
                self.content.recordPromptRoll(category: prompt.category, isSeriesOrShare: self.seriesTarget > 1)
            }

            let isSeriesComplete = self.rolls.count == self.seriesTarget && self.seriesTarget > 1
            self.showAurora = isSeriesComplete
            self.haptics.playReveal(isWinBurst: isSeriesComplete)

            withAnimation(.spring(response: 0.9, dampingFraction: 0.65)) {
                self.fluidOffsetX = 0
                self.fluidEnergy = 0.0
            }

            let tailDelay = UInt64(duration * 0.22 * 1_000_000_000)
            try? await Task.sleep(nanoseconds: tailDelay)
            guard !Task.isCancelled else { return }

            self.isRolling = false

            if isSeriesComplete {
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                if !Task.isCancelled {
                    withAnimation(.easeOut(duration: 0.4)) { self.showAurora = false }
                }
            }
        }
    }

    private func startTableFlatMonitor() {
        guard motionManager.isDeviceMotionAvailable, !motionManager.isDeviceMotionActive else { return }
        motionManager.deviceMotionUpdateInterval = 0.25
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let g = motion?.gravity else { return }
            let flatFaceDown = g.z > 0.78
            if self.isTableFlat != flatFaceDown {
                self.isTableFlat = flatFaceDown
                if flatFaceDown {
                    self.isBackScreenAwake = true
                }
            }
        }
    }

    private func startIdleWatch() {
        idleWatchTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                guard let self else { return }
                if Date().timeIntervalSince(self.lastInteraction) > 15 {
                    self.particlesActive = false
                }
            }
        }
    }
}
