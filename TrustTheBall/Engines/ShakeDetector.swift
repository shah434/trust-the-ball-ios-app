import CoreMotion
import Foundation

@MainActor
final class ShakeDetector {
    private let manager = CMMotionManager()
    private var lastTrigger: Date = .distantPast
    private var axisSpikeTimes: [TimeInterval] = [0, 0, 0]

    var isEnabled: Bool = true
    var isSuppressed: Bool = false
    var onShake: (() -> Void)?

    private let threshold: Double = 1.35
    private let vectorThreshold: Double = 1.55
    private let axisWindow: TimeInterval = 0.22
    private let cooldown: TimeInterval = 0.75
    private var lastVectorSpike: TimeInterval = 0

    func start() {
        guard manager.isAccelerometerAvailable, !manager.isAccelerometerActive else { return }
        manager.accelerometerUpdateInterval = 1.0 / 30.0 // Battery-safe 30Hz polling
        manager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let self, let a = data?.acceleration else { return }
            self.evaluate(ax: a.x, ay: a.y, az: a.z)
        }
    }

    func stop() {
        if manager.isAccelerometerActive {
            manager.stopAccelerometerUpdates()
        }
    }

    private func evaluate(ax: Double, ay: Double, az: Double) {
        guard isEnabled, !isSuppressed else { return }
        let now = Date()
        guard now.timeIntervalSince(lastTrigger) >= cooldown else { return }

        let t = now.timeIntervalSince1970
        let mags = [abs(ax), abs(ay), abs(az)]
        for i in 0..<3 where mags[i] > threshold {
            axisSpikeTimes[i] = t
        }

        let vectorMag = sqrt(ax * ax + ay * ay + az * az)
        let activeAxes = axisSpikeTimes.filter { (t - $0) <= axisWindow }.count
        let doubleVectorPulse = vectorMag > vectorThreshold && (t - lastVectorSpike) <= axisWindow && (t - lastVectorSpike) >= 0.03

        if vectorMag > vectorThreshold && (t - lastVectorSpike) > axisWindow {
            lastVectorSpike = t
        }

        if activeAxes >= 2 || doubleVectorPulse {
            lastTrigger = now
            axisSpikeTimes = [0, 0, 0]
            lastVectorSpike = 0
            onShake?()
        }
    }
}
