import SwiftUI

struct SettingsSheetView: View {
    @Binding var themeMode: ThemeMode
    @Binding var daySkin: BallSkin
    @Binding var nightSkin: BallSkin
    @Binding var season: SeasonLayer
    @Binding var shakeEnabled: Bool
    @Binding var hapticsEnabled: Bool
    let isNight: Bool
    let totalRulings: Int
    let yesCount: Int
    let topCategory: String
    let onResetTaste: () -> Void
    let onSelectionHaptic: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var activeTab: Tab = .look

    private enum Tab: String, CaseIterable {
        case look = "Look"
        case feel = "Feel"
    }

    private var activeSkinBinding: Binding<BallSkin> {
        isNight ? $nightSkin : $daySkin
    }

    private var yesPercent: Int {
        guard totalRulings > 0 else { return 0 }
        return Int((Double(yesCount) / Double(totalRulings)) * 100.0)
    }

    var body: some View {
        VStack(spacing: 16) {
            Capsule()
                .fill(textColor.opacity(0.16))
                .frame(width: 34, height: 4)
                .padding(.top, 10)

            // Header: Brand + Tagline + close
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("TRUST THE BALL.")
                        .font(BrandFont.wordmark(size: 15))
                        .tracking(2.2)
                        .foregroundColor(isNight ? Color(hex: 0xE0F2FE) : Color(hex: 0x27221D))
                    Text("When in doubt, ask the ball.")
                        .font(BrandFont.wordmark(size: 12))
                        .tracking(0.6)
                        .foregroundColor(textColor.opacity(0.60))
                }
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(textColor.opacity(0.75))
                        .frame(width: 28, height: 28)
                        .background(textColor.opacity(isNight ? 0.10 : 0.07))
                        .clipShape(Circle())
                }
                .accessibilityLabel("Close settings")
            }
            .padding(.bottom, 8)

            // Underline tabs: Look | Feel
            HStack(spacing: 22) {
                ForEach(Tab.allCases, id: \.self) { tab in
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            activeTab = tab
                        }
                        onSelectionHaptic()
                    } label: {
                        VStack(spacing: 7) {
                            Text(tab.rawValue)
                                .font(.system(size: 13, weight: activeTab == tab ? .bold : .semibold))
                                .foregroundColor(textColor.opacity(activeTab == tab ? 1.0 : 0.48))
                            Rectangle()
                                .fill(activeTab == tab ? (isNight ? Color(hex: 0x93C5FD) : Color(hex: 0x27221D)) : .clear)
                                .frame(height: 2)
                                .cornerRadius(2)
                        }
                        .fixedSize()
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(textColor.opacity(0.08))
                    .frame(height: 1)
            }

            if activeTab == .look {
                VStack(spacing: 0) {
                    // Paired Day / Night Ball row
                    HStack {
                        Text(isNight ? "Night Ball" : "Day Ball")
                            .font(.system(size: 13.5, weight: .medium))
                        Spacer()
                        HStack(spacing: 9) {
                            ForEach(BallSkin.allCases) { skin in
                                let selected = activeSkinBinding.wrappedValue == skin
                                let p = SkinPalette.palette(for: skin)
                                Button {
                                    activeSkinBinding.wrappedValue = skin
                                    onSelectionHaptic()
                                } label: {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: p.dotGradient,
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 21, height: 21)
                                        .overlay(
                                            Circle()
                                                .stroke(selected ? (isNight ? Color(hex: 0x93C5FD) : Color(hex: 0x27221D)) : .clear, lineWidth: 2)
                                                .padding(-3)
                                        )
                                }
                                .accessibilityLabel(skin.displayName)
                            }
                        }
                    }
                    .padding(.vertical, 13)

                    divider

                    // Backdrop picker
                    HStack {
                        Text("Backdrop")
                            .font(.system(size: 13.5, weight: .medium))
                        Spacer()
                        Menu {
                            ForEach(ThemeMode.allCases) { mode in
                                Button {
                                    themeMode = mode
                                    onSelectionHaptic()
                                } label: {
                                    if themeMode == mode {
                                        Label(mode.title, systemImage: "checkmark")
                                    } else {
                                        Text(mode.title)
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text(themeMode.title)
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 10, weight: .bold))
                            }
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(accentText)
                        }
                    }
                    .padding(.vertical, 13)

                    divider

                    // Atmosphere picker
                    HStack {
                        Text("Atmosphere")
                            .font(.system(size: 13.5, weight: .medium))
                        Spacer()
                        Menu {
                            ForEach(SeasonLayer.allCases) { layer in
                                Button {
                                    season = layer
                                    onSelectionHaptic()
                                } label: {
                                    if season == layer {
                                        Label(layer.title, systemImage: "checkmark")
                                    } else {
                                        Text(layer.title)
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text(season.title)
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 10, weight: .bold))
                            }
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(accentText)
                        }
                    }
                    .padding(.vertical, 13)
                }
                .padding(.horizontal, 14)
                .background(cardFill)
                .cornerRadius(18)

                Text(isNight ? "Paired separately from your Day Ball" : "Paired separately from your Night Ball")
                    .font(.system(size: 11))
                    .foregroundColor(textColor.opacity(0.46))
                    .padding(.top, 2)
            } else {
                VStack(spacing: 0) {
                    Toggle("Shake to Roll", isOn: $shakeEnabled)
                        .font(.system(size: 13.5, weight: .medium))
                        .tint(isNight ? Color(hex: 0x3B82F6) : Color(hex: 0x27221D))
                        .padding(.vertical, 9)

                    divider

                    Toggle("Haptics", isOn: $hapticsEnabled)
                        .font(.system(size: 13.5, weight: .medium))
                        .tint(isNight ? Color(hex: 0x3B82F6) : Color(hex: 0x27221D))
                        .padding(.vertical, 9)

                    divider

                    HStack {
                        Text("Your Mix")
                            .font(.system(size: 13.5, weight: .medium))
                        Spacer()
                        Button("Reset Taste") {
                            onResetTaste()
                            onSelectionHaptic()
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(accentText)
                    }
                    .padding(.vertical, 13)
                }
                .padding(.horizontal, 14)
                .background(cardFill)
                .cornerRadius(18)

                Text(footerText)
                    .font(.system(size: 11))
                    .foregroundColor(textColor.opacity(0.48))
                    .padding(.top, 2)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .foregroundColor(textColor)
        .background(sheetBackground.ignoresSafeArea())
        .presentationDetents([.height(342)])
        .presentationDragIndicator(.hidden)
    }

    private var footerText: String {
        if totalRulings == 0 {
            return "0 rulings · Offline · Data Not Collected"
        }
        return "\(totalRulings) rulings · \(yesPercent)% Hard Yes · Mostly \(topCategory)"
    }

    private var textColor: Color {
        isNight ? Color(hex: 0xF8FAFC) : Color(hex: 0x27221D)
    }

    private var accentText: Color {
        isNight ? Color(hex: 0xBFDBFE) : Color(hex: 0x27221D).opacity(0.76)
    }

    private var cardFill: Color {
        isNight ? Color.white.opacity(0.05) : Color(hex: 0x27221D).opacity(0.045)
    }

    private var divider: some View {
        Rectangle()
            .fill(textColor.opacity(0.07))
            .frame(height: 1)
    }

    private var sheetBackground: some View {
        Group {
            if isNight {
                LinearGradient(
                    colors: [Color(hex: 0x11192D), Color(hex: 0x0A0F1C)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            } else {
                Color(hex: 0xFCFAF5)
            }
        }
    }
}
