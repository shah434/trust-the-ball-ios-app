import SwiftUI

struct BallSphereView: View {
    let skin: BallSkin
    let isNight: Bool
    let idleWord: String
    let currentVerdict: Verdict?
    let rolls: [Verdict]
    let seriesTarget: Int
    let isRolling: Bool
    let showAurora: Bool
    let rollStyle: RollAnimationStyle
    let fluidAngle: Double
    let fluidOffsetX: CGFloat
    let fluidEnergy: Double
    let onTap: () -> Void

    @State private var isPressed = false
    @State private var glowPulse = false

    private var palette: SkinPalette {
        SkinPalette.palette(for: skin)
    }

    var body: some View {
        ZStack {
            // Grounded sphere shadow
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [.black.opacity(isNight ? 0.55 : 0.30), .clear],
                        center: .center,
                        startRadius: 8,
                        endRadius: 88
                    )
                )
                .frame(width: 176, height: 22)
                .offset(y: 138)
                .scaleEffect(isPressed ? 0.92 : 1.0)
                .opacity(isPressed ? 0.45 : 1.0)

            // Main weighted sphere
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [palette.highlight, palette.mid, palette.deep],
                            center: UnitPoint(x: 0.34, y: 0.28),
                            startRadius: 12,
                            endRadius: 148
                        )
                    )
                    .overlay(
                        Circle()
                            .stroke(
                                showAurora ? Color(hex: 0xE0F2FE).opacity(0.85) : (isNight ? palette.rim : .clear),
                                lineWidth: showAurora ? 1.8 : 1.0
                            )
                    )
                    .shadow(color: showAurora ? Color(hex: 0xBAE6FD).opacity(0.62) : .clear, radius: 28)
                    .shadow(color: .black.opacity(isNight ? 0.62 : 0.30), radius: 22, y: 14)

                // Specular top-left catchlight
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.40), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 78, height: 24)
                    .rotationEffect(.degrees(-28))
                    .offset(x: -44, y: -88)
                    .allowsHitTesting(false)

                // Recessed porthole window
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: 0x16397A), Color(hex: 0x0A1A3A), Color(hex: 0x030712)],
                                center: UnitPoint(x: 0.5, y: 0.40),
                                startRadius: 6,
                                endRadius: 96
                            )
                        )
                        .overlay(
                            Circle()
                                .stroke(
                                    showAurora ? Color(hex: 0xE0F2FE) : Color(hex: 0xBFDBFE).opacity(0.28),
                                    lineWidth: showAurora ? 2.0 : 1.5
                                )
                        )

                    // Damped fluid churn layer
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: 0x93C5FD).opacity(0.22), .clear],
                                center: UnitPoint(x: 0.28, y: 0.32),
                                startRadius: 2,
                                endRadius: 64
                            )
                        )
                        .overlay(
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [Color(hex: 0x38BDF8).opacity(0.18), .clear],
                                        center: UnitPoint(x: 0.72, y: 0.68),
                                        startRadius: 2,
                                        endRadius: 64
                                    )
                                )
                        )
                        .frame(width: 196, height: 196)
                        .offset(x: fluidOffsetX)
                        .rotationEffect(.degrees(fluidAngle))
                        .scaleEffect(1.0 + fluidEnergy * 0.06)
                        .opacity(0.26 + fluidEnergy * 0.62)
                        .allowsHitTesting(false)

                    // Readout inside safe box
                    VStack(spacing: 8) {
                        if let verdict = currentVerdict {
                            Text(verdict.text)
                                .font(.system(size: 18, weight: .heavy))
                                .tracking(0.3)
                                .multilineTextAlignment(.center)
                                .lineLimit(3)
                                .minimumScaleFactor(0.75)
                                .foregroundColor(Color(hex: 0xEEF4FF))
                                .shadow(color: Color(hex: 0x93C5FD).opacity(0.45), radius: 10)
                                .padding(.horizontal, 14)

                            if seriesTarget > 1 {
                                HStack(spacing: 6) {
                                    ForEach(0..<seriesTarget, id: \.self) { idx in
                                        pipView(for: idx < rolls.count ? rolls[idx].polarity : nil)
                                    }
                                }
                            }
                        } else {
                            Text(idleWord)
                                .font(.system(size: 18, weight: .heavy))
                                .tracking(0.4)
                                .foregroundColor(Color(hex: 0xEEF4FF))
                                .shadow(
                                    color: Color(hex: 0x93C5FD).opacity(glowPulse ? 0.85 : 0.30),
                                    radius: glowPulse ? 14 : 6
                                )
                                .shadow(
                                    color: Color(hex: 0x60A5FA).opacity(glowPulse ? 0.45 : 0.14),
                                    radius: glowPulse ? 24 : 12
                                )
                        }
                    }
                    .opacity(isRolling ? 0.30 : 1.0)
                    .scaleEffect(isRolling ? 0.90 : 1.0)
                    .animation(.easeOut(duration: 0.22), value: isRolling)
                }
                .frame(width: 184, height: 184)
                .clipShape(Circle())
            }
            .frame(width: 264, height: 264)
            .scaleEffect(isPressed ? 0.968 : 1.0)
            .rotationEffect(.degrees(rollRotation))
            .offset(y: rollOffsetY)
            .animation(.spring(response: 0.26, dampingFraction: 0.72), value: isPressed)
            .contentShape(Circle())
            .onTapGesture {
                onTap()
            }
            .onLongPressGesture(minimumDuration: 0.01, pressing: { pressing in
                isPressed = pressing
            }, perform: {})
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(currentVerdict?.text ?? idleWord)
        .accessibilityHint("Double tap to get a ruling")
        .onAppear {
            withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) {
                glowPulse = true
            }
        }
    }

    private var rollRotation: Double {
        guard isRolling else { return 0 }
        switch rollStyle {
        case .pendulumSlosh: return 7.0
        case .deepSubmerge: return -3.0
        case .mechanicalDetent: return 2.5
        }
    }

    private var rollOffsetY: CGFloat {
        guard isRolling else { return 0 }
        switch rollStyle {
        case .pendulumSlosh: return -4
        case .deepSubmerge: return 10
        case .mechanicalDetent: return 4
        }
    }

    private func pipView(for polarity: VerdictPolarity?) -> some View {
        let isYes = polarity == .yes
        let isFilled = polarity != nil
        return ZStack {
            Circle()
                .fill(isFilled ? (isYes ? Color(hex: 0xE0F2FE) : Color(hex: 0x334155)) : Color.white.opacity(0.10))
                .frame(width: 22, height: 22)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(isFilled ? 0.55 : 0.20), lineWidth: 1)
                )
            if isFilled {
                Image(systemName: isYes ? "checkmark" : "xmark")
                    .font(.system(size: 10, weight: .black))
                    .foregroundColor(isYes ? Color(hex: 0x0B1020) : Color(hex: 0xE2E8F0))
            }
        }
    }
}
