import CoreHaptics
import UIKit

@MainActor
final class HapticsEngine {
    private var engine: CHHapticEngine?
    var isEnabled: Bool = true

    init() {
        prepare()
    }

    func prepare() {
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
        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.7)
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
        UIImpactFeedbackGenerator(style: deciding ? .heavy : .medium).impactOccurred()
    }

    func playReveal(isWinBurst: Bool) {
        guard isEnabled else { return }
        if isWinBurst {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred(intensity: 0.85)
        }
    }

    func playSelection() {
        guard isEnabled else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
