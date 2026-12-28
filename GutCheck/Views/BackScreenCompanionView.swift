import SwiftUI

/// Full-fidelity outward / Table Mode display synced directly to `GutCheckStore`.
/// Zero buttons or chrome — wakes automatically on roll or when placed flat on a table.
struct BackScreenCompanionView: View {
    @ObservedObject var store: GutCheckStore
    let skin: BallSkin
    let isNight: Bool
    let season: SeasonLayer
    let reduceMotion: Bool
    let onTapRoll: () -> Void

    var body: some View {
        ZStack {
            Group {
                if isNight {
                    RadialGradient(
                        colors: [Color(hex: 0x182340), Color(hex: 0x0B1020), Color(hex: 0x050811)],
                        center: UnitPoint(x: 0.5, y: 0.34),
                        startRadius: 20,
                        endRadius: 520
                    )
                } else {
                    RadialGradient(
                        colors: [.white, Color(hex: 0xF6F5F1), Color(hex: 0xEBE8DF)],
                        center: .center,
                        startRadius: 40,
                        endRadius: 520
                    )
                }
            }
            .ignoresSafeArea()

            StarsBackdropView(isNight: isNight).ignoresSafeArea()

            ParticlesCanvasView(
                season: season,
                isActive: store.particlesActive && store.isBackScreenAwake,
                reduceMotion: reduceMotion,
                gustTrigger: store.gustTrigger
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                if store.isTableFlat {
                    Text("SHAKE LOCKED (FLAT)")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.0)
                        .foregroundColor(isNight ? Color(hex: 0xBFDBFE).opacity(0.85) : Color(hex: 0x27221D).opacity(0.75))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(isNight ? Color(hex: 0x0F172A).opacity(0.72) : Color.white.opacity(0.7))
                        .clipShape(Capsule())
                }

                if let whisper = store.lastAskedWhisper {
                    Text(whisper)
                        .font(.system(size: 13.5, weight: .semibold))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .foregroundColor(isNight ? Color(hex: 0xE2E8F0).opacity(0.58) : Color(hex: 0x27221D).opacity(0.58))
                        .padding(.horizontal, 28)
                }

                BallSphereView(
                    skin: skin,
                    isNight: isNight,
                    idleWord: store.idleWord,
                    currentVerdict: store.currentVerdict,
                    rolls: store.rolls,
                    seriesTarget: store.seriesTarget,
                    isRolling: store.isRolling,
                    showAurora: store.showAurora,
                    rollStyle: store.rollStyle,
                    fluidAngle: store.fluidAngle,
                    fluidOffsetX: store.fluidOffsetX,
                    fluidEnergy: store.fluidEnergy,
                    onTap: onTapRoll
                )
            }

            // Smart Back-Screen Auto-Wake veil
            if !store.isBackScreenAwake && !store.isTableFlat {
                Color.black.opacity(0.86)
                    .ignoresSafeArea()
                    .overlay(
                        VStack(spacing: 6) {
                            Text("ASLEEP")
                                .font(.system(size: 11, weight: .bold))
                                .tracking(1.2)
                            Text("Wakes on roll")
                                .font(.system(size: 10))
                                .opacity(0.65)
                        }
                        .foregroundColor(Color(hex: 0xE2E8F0).opacity(0.52))
                    )
                    .allowsHitTesting(false)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.40), value: store.isBackScreenAwake)
    }
}
