import SwiftUI

struct StarsBackdropView: View {
    let isNight: Bool

    private let stars: [(x: CGFloat, y: CGFloat, size: CGFloat, alpha: Double)] = {
        var rng: UInt64 = 42_1337
        func next() -> Double {
            rng = rng &* 6364136223846793005 &+ 1442695040888963407
            return Double((rng >> 33) & 0xFFFFFF) / Double(0xFFFFFF)
        }
        return (0..<48).map { _ in
            (
                x: CGFloat(next()),
                y: CGFloat(next() * 0.48),
                size: CGFloat(1.1 + next() * 1.9),
                alpha: 0.25 + next() * 0.55
            )
        }
    }()

    var body: some View {
        Canvas(opaque: false, colorMode: .nonLinear, rendersAsynchronously: true) { context, size in
            let clearCenterX = size.width * 0.5
            let clearCenterY = size.height * 0.20
            let clearRx = size.width * 0.42
            let clearRy: CGFloat = 75

            for star in stars {
                let px = star.x * size.width
                let py = star.y * size.height
                let dx = (px - clearCenterX) / max(clearRx, 1)
                let dy = (py - clearCenterY) / clearRy
                let distSq = dx * dx + dy * dy
                let maskFade = min(1.0, max(0.0, (distSq - 0.35) / 0.65))
                let alpha = star.alpha * maskFade
                guard alpha > 0.02 else { continue }

                let rect = CGRect(x: px, y: py, width: star.size, height: star.size)
                context.fill(
                    Path(ellipseIn: rect),
                    with: .color(Color(hex: 0xE2E8F0).opacity(alpha))
                )
            }
        }
        .drawingGroup()
        .opacity(isNight ? 1 : 0)
        .allowsHitTesting(false)
        .animation(.easeInOut(duration: 0.35), value: isNight)
    }
}
