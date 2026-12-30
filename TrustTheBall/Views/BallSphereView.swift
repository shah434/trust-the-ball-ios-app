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
    var isTiedFinal: Bool = false
    let tilt: TiltState
    var rollWobbleAngle: Double = 0
    var rollWobbleY: CGFloat = 0
    var rollScale: CGFloat = 1.0
    var shellSpinAngle: Double = 0
    var reduceMotion: Bool = false
    var onChargeTick: ((Double) -> Void)? = nil
    var onChargedTap: ((Double) -> Void)? = nil
    let onTap: () -> Void

    @State private var isPressed = false
    @State private var glowPulse = false
    @State private var chargeLevel: Double = 0
    @State private var chargeTask: Task<Void, Never>? = nil
    @State private var polarityPulse = false
    @State private var polarityTask: Task<Void, Never>? = nil

    private var palette: SkinPalette {
        SkinPalette.palette(for: skin)
    }

    private var groundShadowTint: Color {
        isNight ? Color(hex: 0x020617) : Color(hex: 0x3A3024)
    }

    var body: some View {
        ZStack {
            // Seamless exponential-fade ground shadow (zero concentric ring edges)
            Circle()
                .fill(
                    RadialGradient(
                        stops: [
                            .init(color: groundShadowTint.opacity(isNight ? 0.56 : 0.26), location: 0.0),
                            .init(color: groundShadowTint.opacity(isNight ? 0.34 : 0.15), location: 0.28),
                            .init(color: groundShadowTint.opacity(isNight ? 0.14 : 0.06), location: 0.56),
                            .init(color: groundShadowTint.opacity(isNight ? 0.04 : 0.015), location: 0.80),
                            .init(color: .clear, location: 1.0)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 116
                    )
                )
                .frame(width: 256, height: 256)
                .scaleEffect(x: 1.0, y: 0.18)
                .offset(y: 164)
                .scaleEffect(isPressed ? 0.94 : 1.0)
                .opacity(isPressed ? 0.60 : 1.0)

            // Main weighted sphere
            ZStack {
                // Spinning outer shell & specular shine (keeps porthole upright)
                ZStack {
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    stops: [
                                        .init(color: palette.highlight, location: 0.0),
                                        .init(color: palette.mid, location: 0.46),
                                        .init(color: palette.deep, location: 0.86),
                                        .init(color: palette.deep.opacity(0.95), location: 1.0)
                                    ],
                                    center: UnitPoint(x: 0.30, y: 0.24),
                                    startRadius: 8,
                                    endRadius: 172
                                )
                            )
                            .overlay(
                                // 3D spherical curvature vignette along outer circumference
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            stops: [
                                                .init(color: .clear, location: 0.0),
                                                .init(color: .clear, location: 0.68),
                                                .init(color: .black.opacity(skin == .pearl ? 0.22 : 0.42), location: 1.0)
                                            ],
                                            center: .center,
                                            startRadius: 0,
                                            endRadius: 148
                                        )
                                    )
                            )
                            .shadow(
                                color: groundShadowTint.opacity(isNight ? 0.58 : 0.24),
                                radius: 26,
                                y: 14
                            )

                        // Subtle bottom-right reflected bounce light to separate sphere from dark/warm backdrops
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        (skin == .pearl ? Color.white : palette.rim).opacity(isNight ? 0.34 : 0.22),
                                        .clear
                                    ],
                                    center: UnitPoint(x: 0.78, y: 0.80),
                                    startRadius: 4,
                                    endRadius: 120
                                )
                            )
                            .allowsHitTesting(false)

                        // Curved upper-left edge rim shine
                        Circle()
                            .trim(from: 0.56, to: 0.78)
                            .stroke(
                                LinearGradient(
                                    colors: [.clear, .white.opacity(skin == .pearl ? 0.62 : 0.28), .clear],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                style: StrokeStyle(lineWidth: 2.2, lineCap: .round)
                            )
                            .padding(3)
                            .allowsHitTesting(false)

                        // Subtle lower-right rim bounce shine
                        Circle()
                            .trim(from: 0.06, to: 0.24)
                            .stroke(
                                LinearGradient(
                                    colors: [.clear, .white.opacity(skin == .pearl ? 0.38 : 0.16), .clear],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                style: StrokeStyle(lineWidth: 1.8, lineCap: .round)
                            )
                            .padding(3)
                            .allowsHitTesting(false)
                    }
                    .drawingGroup()

                    // Tilt-isolated studio sheen (moves at 30Hz without re-rendering outer shell)
                    TiltSheenLayer(skin: skin, tilt: tilt, reduceMotion: reduceMotion)
                }
                .rotationEffect(.degrees(reduceMotion ? 0 : shellSpinAngle))
                .overlay(
                    Circle()
                        .stroke(
                            showAurora ? palette.trimColor.opacity(0.82) : .clear,
                            lineWidth: showAurora ? 1.8 : 0
                        )
                        .allowsHitTesting(false)
                )
                .shadow(color: showAurora ? palette.trimColor.opacity(0.55) : palette.ambientColor.opacity(isNight ? 0.24 : 0.18), radius: 32)

                // Recessed porthole window
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: 0x16397A), Color(hex: 0x0A1A3A), Color(hex: 0x030712)],
                                center: UnitPoint(x: 0.5, y: 0.40),
                                startRadius: 6,
                                endRadius: 108
                            )
                        )
                        .overlay(
                            Circle()
                                .stroke(
                                    portholeRingColor,
                                    lineWidth: (showAurora || chargeLevel > 0.05 || polarityPulse) ? 2.2 : 1.25
                                )
                                .animation(.easeOut(duration: 0.28), value: polarityPulse)
                                .animation(.easeOut(duration: 0.16), value: chargeLevel)
                        )

                    // Damped fluid churn layer (tilt-isolated)
                    TiltFluidLayer(
                        tilt: tilt,
                        fluidOffsetX: fluidOffsetX,
                        fluidAngle: fluidAngle,
                        fluidEnergy: fluidEnergy,
                        chargeLevel: chargeLevel,
                        reduceMotion: reduceMotion
                    )

                    // Readout inside safe box (tilt-isolated)
                    TiltReadoutWrapper(tilt: tilt, reduceMotion: reduceMotion) {
                        VStack(spacing: 8) {
                        if isTiedFinal && !isRolling {
                            Text("MATCH POINT")
                                .font(.system(size: 11, weight: .heavy))
                                .tracking(1.4)
                                .foregroundStyle(Color(hex: 0xFDE68A))
                                .transition(.opacity)
                        }

                        if let verdict = currentVerdict {
                            Text(verdict.text)
                                .font(.system(size: 24, weight: .heavy))
                                .tracking(0.3)
                                .multilineTextAlignment(.center)
                                .lineLimit(3)
                                .minimumScaleFactor(0.62)
                                .foregroundStyle(Color(hex: 0xEEF4FF))
                                .shadow(color: (isNight ? Color(hex: 0x93C5FD) : .white).opacity(0.55), radius: 10)
                                .frame(maxWidth: 158)
                                .blur(radius: isRolling ? 5.0 : 0.0)
                                .scaleEffect(isRolling ? 0.84 : 1.0)
                                .animation(.spring(response: 0.38, dampingFraction: 0.74), value: verdict.id)

                            if seriesTarget > 1 {
                                HStack(spacing: 6) {
                                    ForEach(0..<seriesTarget, id: \.self) { idx in
                                        pipView(for: idx < rolls.count ? rolls[idx].polarity : nil)
                                    }
                                }
                            }
                        } else {
                            ZStack {
                                // Fixed-radius glow layer; animate only opacity to avoid per-frame blur re-rasterization
                                Text(idleWord)
                                    .font(.system(size: 25, weight: .heavy))
                                    .tracking(0.6)
                                    .foregroundStyle(isNight ? Color(hex: 0x93C5FD) : .white)
                                    .shadow(color: (isNight ? Color(hex: 0x93C5FD) : .white).opacity(0.90), radius: 12)
                                    .shadow(color: (isNight ? Color(hex: 0x60A5FA) : .white).opacity(0.50), radius: 22)
                                    .opacity(glowPulse ? 1.0 : 0.35)

                                Text(idleWord)
                                    .font(.system(size: 25, weight: .heavy))
                                    .tracking(0.6)
                                    .foregroundStyle(Color(hex: 0xEEF4FF))
                            }
                        }
                        }
                        .opacity(isRolling ? 0.25 : 1.0)
                        .scaleEffect(isRolling ? 0.90 : (1.0 + chargeLevel * 0.04))
                        .animation(.easeOut(duration: 0.22), value: isRolling)
                    }
                }
                .frame(width: 218, height: 218)
                .clipShape(Circle())
            }
            .frame(width: 316, height: 316)
            .scaleEffect((isPressed ? (0.968 - chargeLevel * 0.018) : 1.0) * rollScale)
            .rotationEffect(.degrees(rollWobbleAngle != 0 ? rollWobbleAngle : rollRotation))
            .offset(y: rollWobbleY != 0 ? rollWobbleY : rollOffsetY)
            .animation(.spring(response: 0.26, dampingFraction: 0.72), value: isPressed)
            .contentShape(Circle())
            .onTapGesture {
                onTap()
            }
            .onLongPressGesture(minimumDuration: 0.01, pressing: { pressing in
                handlePressChange(pressing)
            }, perform: {})
            .onChange(of: currentVerdict?.id) { _, newValue in
                guard newValue != nil else { return }
                polarityTask?.cancel()
                polarityPulse = true
                polarityTask = Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(950))
                    guard !Task.isCancelled else { return }
                    polarityPulse = false
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(currentVerdict?.text ?? idleWord)
        .accessibilityHint("Double tap to get a ruling")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(named: "Charged Roll") {
            if let onChargedTap {
                onChargedTap(1.0)
            } else {
                onTap()
            }
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) {
                glowPulse = true
            }
        }
        .onChange(of: reduceMotion) { _, reduced in
            if reduced {
                glowPulse = false
            } else {
                withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) {
                    glowPulse = true
                }
            }
        }
    }

    private var portholeRingColor: Color {
        if showAurora || chargeLevel > 0.25 {
            return palette.trimColor.opacity(0.88)
        }
        if isTiedFinal && !isRolling {
            return palette.trimColor.opacity(0.75)
        }
        return palette.trimColor.opacity(isNight ? 0.42 : 0.36)
    }

    private func handlePressChange(_ pressing: Bool) {
        isPressed = pressing
        if pressing {
            guard !isRolling else { return }
            chargeTask?.cancel()
            chargeTask = Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(220))
                guard !Task.isCancelled else { return }
                let steps = 5
                for step in 1...steps {
                    guard !Task.isCancelled else { return }
                    let progress = Double(step) / Double(steps)
                    withAnimation(.easeOut(duration: 0.12)) {
                        chargeLevel = progress
                    }
                    onChargeTick?(progress)
                    try? await Task.sleep(for: .milliseconds(150 - step * 14))
                }
            }
        } else {
            chargeTask?.cancel()
            chargeTask = nil
            let releasedPower = chargeLevel
            withAnimation(.easeOut(duration: 0.18)) {
                chargeLevel = 0
            }
            if releasedPower > 0.08 {
                onChargedTap?(releasedPower)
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
                    .foregroundStyle(isYes ? Color(hex: 0x0B1020) : Color(hex: 0xE2E8F0))
            }
        }
    }
}

private struct TiltSheenLayer: View {
    let skin: BallSkin
    let tilt: TiltState
    let reduceMotion: Bool

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        .white.opacity(skin == .pearl ? 0.55 : 0.26),
                        .white.opacity(skin == .pearl ? 0.16 : 0.07),
                        .clear
                    ],
                    center: UnitPoint(x: 0.28, y: 0.22),
                    startRadius: 4,
                    endRadius: 118
                )
            )
            .offset(
                x: -(reduceMotion ? 0 : tilt.x * 5),
                y: -(reduceMotion ? 0 : tilt.y * 5)
            )
            .allowsHitTesting(false)
    }
}

private struct TiltFluidLayer: View {
    let tilt: TiltState
    let fluidOffsetX: CGFloat
    let fluidAngle: Double
    let fluidEnergy: Double
    let chargeLevel: Double
    let reduceMotion: Bool

    var body: some View {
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
            .frame(width: 218, height: 218)
            .drawingGroup()
            .offset(
                x: fluidOffsetX + (reduceMotion ? 0 : tilt.x * 4),
                y: reduceMotion ? 0 : tilt.y * 4
            )
            .rotationEffect(.degrees(fluidAngle + chargeLevel * 95))
            .scaleEffect(1.0 + fluidEnergy * 0.06 + chargeLevel * 0.05)
            .opacity(0.26 + fluidEnergy * 0.62 + chargeLevel * 0.32)
            .allowsHitTesting(false)
    }
}

private struct TiltReadoutWrapper<Content: View>: View {
    let tilt: TiltState
    let reduceMotion: Bool
    @ViewBuilder let content: Content

    var body: some View {
        content
            .offset(
                x: reduceMotion ? 0 : tilt.x * 2.5,
                y: reduceMotion ? 0 : tilt.y * 2.5
            )
    }
}
