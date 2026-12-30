import SwiftUI

struct ParticlesCanvasView: View {
    let season: SeasonLayer
    let isActive: Bool
    let reduceMotion: Bool
    let gustTrigger: Int

    var body: some View {
        if season == .off || reduceMotion || !isActive {
            EmptyView()
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                Canvas(opaque: false, colorMode: .nonLinear, rendersAsynchronously: true) { context, size in
                    Self.drawParticles(
                        context: context,
                        size: size,
                        time: timeline.date.timeIntervalSinceReferenceDate,
                        season: season
                    )
                }
            }
            .allowsHitTesting(false)
        }
    }

    static func drawParticles(context: GraphicsContext, size: CGSize, time: TimeInterval, season: SeasonLayer) {
        guard season != .off else { return }
        let sizeScale = 1.35
        for i in 0..<28 {
            let fi = Double(i)
            let seedX = (sin(fi * 12.9898) * 43758.5453).truncatingRemainder(dividingBy: 1)
            let baseX = abs(seedX)
            let rainSpeed = 0.42 + Double(i % 5) * 0.04
            let driftSpeed = 0.045 + Double(i % 6) * 0.012
            let speed = season == .rain ? rainSpeed : driftSpeed
            let rawY = (baseX + time * speed).truncatingRemainder(dividingBy: 1.12)
            let y = (rawY - 0.06) * size.height
            let sway = season == .rain ? -12.0 * rawY : sin(time * 0.9 + fi) * 14.0
            let x = baseX * size.width + sway

            switch season {
            case .snow:
                let r = CGFloat((1.6 + Double(i % 3) * 0.9) * sizeScale)
                context.fill(
                    Path(ellipseIn: CGRect(x: x, y: y, width: r * 2, height: r * 2)),
                    with: .color(Color(hex: 0x788091).opacity(0.30))
                )
            case .leaves:
                let w = CGFloat((6.0 + Double(i % 3) * 2.0) * sizeScale)
                let h = CGFloat(3.4 * sizeScale)
                var leaf = context
                leaf.translateBy(x: x, y: y)
                leaf.rotate(by: .radians(time * 0.7 + fi))
                leaf.fill(
                    Path(ellipseIn: CGRect(x: -w / 2, y: -h / 2, width: w, height: h)),
                    with: .color(Color(hex: 0xC25822).opacity(0.42))
                )
            case .rain:
                var path = Path()
                path.move(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x - 3 * sizeScale, y: y + 12 * sizeScale))
                context.stroke(path, with: .color(Color(hex: 0x4B6991).opacity(0.24)), lineWidth: 1.2 * sizeScale)
            case .off:
                break
            }
        }
    }
}
