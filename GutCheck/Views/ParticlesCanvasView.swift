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
        Canvas { context, size in
            for star in stars {
                let rect = CGRect(
                    x: star.x * size.width,
                    y: star.y * size.height,
                    width: star.size,
                    height: star.size
                )
                context.fill(
                    Path(ellipseIn: rect),
                    with: .color(Color(hex: 0xE2E8F0).opacity(star.alpha))
                )
            }
        }
        // Soft radial mask clears stars cleanly behind the Ask anything... / Feeling Lucky text band
        .mask(
            GeometryReader { geo in
                ZStack {
                    Color.white
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [.black, .black, .clear],
                                center: .center,
                                startRadius: 10,
                                endRadius: geo.size.width * 0.46
                            )
                        )
                        .frame(width: geo.size.width * 0.85, height: 150)
                        .position(x: geo.size.width * 0.5, y: geo.size.height * 0.20)
                        .blendMode(.destinationOut)
                }
                .compositingGroup()
            }
        )
        .opacity(isNight ? 1 : 0)
        .allowsHitTesting(false)
        .animation(.easeInOut(duration: 0.35), value: isNight)
    }
}

struct ParticlesCanvasView: View {
    let season: SeasonLayer
    let isActive: Bool
    let reduceMotion: Bool
    let gustTrigger: Int

    var body: some View {
        if season == .off || reduceMotion || !isActive {
            EmptyView()
        } else {
            TimelineView(.periodic(from: .now, by: 1.0 / 30.0)) { timeline in
                Canvas { context, size in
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
                let r = CGFloat(1.6 + Double(i % 3) * 0.9)
                context.fill(
                    Path(ellipseIn: CGRect(x: x, y: y, width: r * 2, height: r * 2)),
                    with: .color(Color(hex: 0x788091).opacity(0.30))
                )
            case .leaves:
                let w = CGFloat(6.0 + Double(i % 3) * 2.0)
                let h = CGFloat(3.4)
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
                path.addLine(to: CGPoint(x: x - 3, y: y + 12))
                context.stroke(path, with: .color(Color(hex: 0x4B6991).opacity(0.24)), lineWidth: 1.2)
            case .off:
                break
            }
        }
    }
}
