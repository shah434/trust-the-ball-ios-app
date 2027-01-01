import SwiftUI

struct ShareCardView: View {
    let mode: AppMode
    let contextQuestion: String?
    let verdict: Verdict
    let rolls: [Verdict]
    let seriesTarget: Int
    let skin: BallSkin
    let isNight: Bool
    let season: SeasonLayer

    private var palette: SkinPalette { SkinPalette.palette(for: skin) }

    private var yesCount: Int {
        rolls.filter { $0.polarity == .yes }.count
    }

    var body: some View {
        ZStack {
            // Backdrop
            if isNight {
                RadialGradient(
                    colors: [Color(hex: 0x1C2A4D), Color(hex: 0x0B1122), Color(hex: 0x050812)],
                    center: UnitPoint(x: 0.5, y: 0.25),
                    startRadius: 20,
                    endRadius: 560
                )
            } else {
                RadialGradient(
                    colors: [.white, Color(hex: 0xF6F5F1), Color(hex: 0xEBE8DF)],
                    center: .center,
                    startRadius: 40,
                    endRadius: 560
                )
            }

            // 70% ball-matched ambient light wash
            RadialGradient(
                colors: [
                    palette.ambientColor.opacity(isNight ? 0.34 : 0.24),
                    palette.ambientColor.opacity(isNight ? 0.14 : 0.08),
                    .clear
                ],
                center: .center,
                startRadius: 24,
                endRadius: 340
            )

            // Deterministic static particle snapshot
            Canvas { context, size in
                ParticlesCanvasView.drawParticles(context: context, size: size, time: 14.2, season: season)
            }

            VStack(spacing: 0) {
                // Top quiet context
                Text(headerLabel)
                    .font(.system(size: contextQuestion == nil ? 13 : 22, weight: contextQuestion == nil ? .heavy : .bold))
                    .tracking(contextQuestion == nil ? 2.4 : -0.2)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(isNight ? Color(hex: 0xE2E8F0).opacity(0.88) : Color(hex: 0x27221D).opacity(0.82))
                    .padding(.horizontal, 52)
                    .padding(.top, 78)

                Spacer()

                // Dead-center hero sphere
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [palette.highlight, palette.mid, palette.deep],
                                center: UnitPoint(x: 0.34, y: 0.28),
                                startRadius: 12,
                                endRadius: 165
                            )
                        )
                        .frame(width: 280, height: 280)
                        .overlay(Circle().stroke(palette.trimColor.opacity(isNight ? 0.34 : 0.24), lineWidth: 2))
                        .shadow(color: palette.ambientColor.opacity(isNight ? 0.32 : 0.22), radius: 34, y: 10)
                        .shadow(color: .black.opacity(isNight ? 0.35 : 0.18), radius: 22, y: 14)

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: 0x1A438A), Color(hex: 0x091633), Color(hex: 0x040917)],
                                center: UnitPoint(x: 0.5, y: 0.40),
                                startRadius: 8,
                                endRadius: 108
                            )
                        )
                        .frame(width: 196, height: 196)
                        .overlay(Circle().stroke(palette.trimColor.opacity(0.68), lineWidth: 2))

                    Text(verdict.text)
                        .font(.system(size: 22, weight: .heavy))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                        .frame(width: 164)
                        .shadow(color: palette.trimColor.opacity(0.42), radius: 12)
                }

                if seriesTarget > 1 && rolls.count == seriesTarget {
                    Text("OFFICIAL RULING · \(yesCount)/\(seriesTarget) YES")
                        .font(.system(size: 13, weight: .heavy))
                        .tracking(1.6)
                        .foregroundStyle(isNight ? Color(hex: 0xBFDBFE) : Color(hex: 0x27221D).opacity(0.76))
                        .padding(.top, 26)
                }

                Spacer()

                VStack(spacing: 5) {
                    Text("TRUST THE BALL")
                        .font(BrandFont.wordmark(size: 17))
                        .tracking(2.8)
                        .foregroundStyle(isNight ? Color(hex: 0xE0F2FE).opacity(0.85) : Color(hex: 0x27221D).opacity(0.82))
                    Text("When in doubt, ask the ball.")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(isNight ? Color(hex: 0xE2E8F0).opacity(0.55) : Color(hex: 0x27221D).opacity(0.55))
                }
                .padding(.bottom, 48)
            }
        }
        .frame(width: 540, height: 675) // Rendered at 2x -> 1080x1350
    }

    private var headerLabel: String {
        if let q = contextQuestion, !q.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "“\(q)”"
        }
        return mode == .classic ? "CLASSIC" : "FEELING LUCKY"
    }
}

@MainActor
enum ShareCardRenderer {
    static func renderImage(
        mode: AppMode,
        contextQuestion: String?,
        verdict: Verdict,
        rolls: [Verdict],
        seriesTarget: Int,
        skin: BallSkin,
        isNight: Bool,
        season: SeasonLayer
    ) -> UIImage? {
        let view = ShareCardView(
            mode: mode,
            contextQuestion: contextQuestion,
            verdict: verdict,
            rolls: rolls,
            seriesTarget: seriesTarget,
            skin: skin,
            isNight: isNight,
            season: season
        )
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2.0
        return renderer.uiImage
    }
}
