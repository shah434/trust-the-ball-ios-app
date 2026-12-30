import CoreHaptics
import UIKit

@MainActor
final class HapticsEngine {
    private var engine: CHHapticEngine?
    private let softGenerator = UIImpactFeedbackGenerator(style: .soft)
    private let lightGenerator = UIImpactFeedbackGenerator(style: .light)
    private let mediumGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let heavyGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private let rigidGenerator = UIImpactFeedbackGenerator(style: .rigid)
    private let selectionGenerator = UISelectionFeedbackGenerator()
    private let notificationGenerator = UINotificationFeedbackGenerator()
    var isEnabled: Bool = true

    init() {
        prepare()
    }

    func prepare() {
        softGenerator.prepare()
        lightGenerator.prepare()
        rigidGenerator.prepare()
        selectionGenerator.prepare()
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            engine?.resetHandler = { [weak self] in
                Task { @MainActor in self?.prepare() }
            }
            try engine?.start()
        } catch {
            engine = nil
        }
    }

    func playPress() {
        guard isEnabled else { return }
        if let engine, CHHapticEngine.capabilitiesForHardware().supportsHaptics {
            let events = [
                CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.25)
                    ],
                    relativeTime: 0
                ),
                CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.65),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.72)
                    ],
                    relativeTime: 0.045
                )
            ]
            if let pattern = try? CHHapticPattern(events: events, parameters: []),
               let player = try? engine.makePlayer(with: pattern) {
                try? player.start(atTime: 0)
                return
            }
        }
        heavyGenerator.impactOccurred(intensity: 0.95)
        heavyGenerator.prepare()
    }

    func playRollStart(deciding: Bool) {
        guard isEnabled else { return }
        if let engine, CHHapticEngine.capabilitiesForHardware().supportsHaptics {
            let intensity: Float = deciding ? 0.95 : 0.75
            let sharpness: Float = deciding ? 0.65 : 0.45
            let events = [
                CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
                    ],
                    relativeTime: 0
                ),
                CHHapticEvent(
                    eventType: .hapticTransient,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.42),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.55)
                    ],
                    relativeTime: 0.14
                )
            ]
            if let pattern = try? CHHapticPattern(events: events, parameters: []),
               let player = try? engine.makePlayer(with: pattern) {
                try? player.start(atTime: 0)
                return
            }
        }
        let fallback = deciding ? heavyGenerator : mediumGenerator
        fallback.impactOccurred()
        fallback.prepare()
    }

    func playReveal(isWinBurst: Bool) {
        guard isEnabled else { return }
        if isWinBurst {
            notificationGenerator.notificationOccurred(.success)
            notificationGenerator.prepare()
        } else {
            rigidGenerator.impactOccurred(intensity: 0.85)
            rigidGenerator.prepare()
        }
    }

    func playSelection() {
        guard isEnabled else { return }
        selectionGenerator.selectionChanged()
        selectionGenerator.prepare()
    }

    func playChargeTick(progress: Double) {
        guard isEnabled else { return }
        let clamped = min(max(progress, 0.0), 1.0)
        if let engine, CHHapticEngine.capabilitiesForHardware().supportsHaptics {
            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: Float(0.28 + 0.58 * clamped)),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: Float(0.35 + 0.50 * clamped))
                ],
                relativeTime: 0
            )
            if let pattern = try? CHHapticPattern(events: [event], parameters: []),
               let player = try? engine.makePlayer(with: pattern) {
                try? player.start(atTime: 0)
                return
            }
        }
        lightGenerator.impactOccurred(intensity: CGFloat(0.35 + 0.60 * clamped))
        lightGenerator.prepare()
    }
}
