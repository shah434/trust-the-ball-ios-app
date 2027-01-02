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
    @State private var showResetConfirm = false
    @Namespace private var tabSwitchNS

    private enum Tab: String, CaseIterable {
        case look = "Look"
        case feel = "Feel"
    }

    private var activeSkinBinding: Binding<BallSkin> {
        isNight ? $nightSkin : $daySkin
    }

    private var activePalette: SkinPalette {
        SkinPalette.palette(for: isNight ? nightSkin : daySkin)
    }

    private var yesPercent: Int {
        guard totalRulings > 0 else { return 0 }
        return Int((Double(yesCount) / Double(totalRulings)) * 100.0)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // Header: Brand + Tagline + close
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("TRUST THE BALL")
                            .font(BrandFont.wordmark(size: 15))
                            .tracking(2.2)
                            .foregroundStyle(isNight ? Color(hex: 0xE0F2FE) : Color(hex: 0x27221D))
                        Text("When in doubt, ask the ball")
                            .font(.subheadline)
                            .foregroundStyle(textColor.opacity(0.60))
                    }
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(isNight ? Color(hex: 0xF8FAFC).opacity(0.78) : Color(hex: 0x27221D).opacity(0.68))
                            .frame(width: 28, height: 28)
                            .background(isNight ? Color(hex: 0x93C5FD).opacity(0.10) : Color(hex: 0x27221D).opacity(0.05))
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(isNight ? Color(hex: 0x93C5FD).opacity(0.18) : Color(hex: 0x27221D).opacity(0.08), lineWidth: 1)
                            )
                    }
                    .frame(width: 30, height: 44)
                    .contentShape(Rectangle())
                    .accessibilityLabel("Close settings")
                }
                .padding(.top, 26)
                .padding(.bottom, 4)

                HStack(spacing: 4) {
                    ForEach(Tab.allCases, id: \.self) { tab in
                        let selected = activeTab == tab
                        Button {
                            withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                                activeTab = tab
                            }
                            onSelectionHaptic()
                        } label: {
                            Text(tab.rawValue)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(selected ? textColor : textColor.opacity(0.62))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background {
                                    if selected {
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(isNight ? Color.white.opacity(0.16) : Color.white)
                                            .shadow(color: .black.opacity(isNight ? 0.18 : 0.08), radius: 3, y: 1)
                                            .matchedGeometryEffect(id: "settingsTab", in: tabSwitchNS)
                                    }
                                }
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(3)
                .background(isNight ? Color.white.opacity(0.07) : Color(hex: 0x27221D).opacity(0.07))
                .clipShape(.rect(cornerRadius: 10))

                if activeTab == .look {
                    VStack(spacing: 0) {
                        // Paired Day / Night Ball row
                        HStack {
                            Text(isNight ? "Night Ball" : "Day Ball")
                                .font(.subheadline.weight(.medium))
                            Spacer()
                            HStack(spacing: 2) {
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
                                                    .stroke(skin == .pearl ? Color.black.opacity(isNight ? 0.25 : 0.16) : .clear, lineWidth: 1)
                                            )
                                            .overlay(
                                                Circle()
                                                    .stroke(selected ? (isNight ? Color(hex: 0x93C5FD) : Color(hex: 0x27221D)) : .clear, lineWidth: 2)
                                                    .padding(-3)
                                            )
                                            .frame(minWidth: 32, minHeight: 44)
                                            .contentShape(Rectangle())
                                    }
                                    .accessibilityLabel(skin.displayName)
                                    .accessibilityAddTraits(selected ? .isSelected : [])
                                }
                            }
                        }
                        .padding(.vertical, 6)

                        divider

                        // Backdrop picker
                        HStack {
                            Text("Backdrop")
                                .font(.subheadline.weight(.medium))
                            Spacer()
                            Menu {
                                Picker("Backdrop", selection: $themeMode) {
                                    ForEach(ThemeMode.allCases) { mode in
                                        Text(mode.title).tag(mode)
                                    }
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Text(themeMode.title)
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(.caption2.weight(.bold))
                                }
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(accentText)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                            }
                            .onChange(of: themeMode) { _, _ in
                                onSelectionHaptic()
                            }
                        }
                        .padding(.vertical, 4)

                        divider

                        // Atmosphere picker
                        HStack {
                            Text("Atmosphere")
                                .font(.subheadline.weight(.medium))
                            Spacer()
                            Menu {
                                Picker("Atmosphere", selection: $season) {
                                    ForEach(SeasonLayer.allCases) { layer in
                                        Text(layer.title).tag(layer)
                                    }
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Text(season.title)
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(.caption2.weight(.bold))
                                }
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(accentText)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                            }
                            .onChange(of: season) { _, _ in
                                onSelectionHaptic()
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .padding(.horizontal, 14)
                    .background(cardFill)
                    .clipShape(.rect(cornerRadius: 18))
                } else {
                    VStack(spacing: 0) {
                        Toggle("Shake to Roll", isOn: $shakeEnabled)
                            .font(.subheadline.weight(.medium))
                            .tint(switchTint)
                            .padding(.vertical, 9)

                        divider

                        Toggle("Haptics", isOn: $hapticsEnabled)
                            .font(.subheadline.weight(.medium))
                            .tint(switchTint)
                            .padding(.vertical, 9)

                        divider

                        HStack {
                            Text("Your Mix")
                                .font(.subheadline.weight(.medium))
                            Spacer()
                            Button("Reset Taste") {
                                showResetConfirm = true
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(accentText)
                            .tint(accentText)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .padding(.vertical, 4)
                    }
                    .padding(.horizontal, 14)
                    .background(cardFill)
                    .clipShape(.rect(cornerRadius: 18))
                }

                Text(footerText)
                    .font(.caption)
                    .foregroundStyle(textColor.opacity(0.48))
                    .padding(.top, 2)

                Text(versionText)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(textColor.opacity(0.32))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .scrollIndicators(.hidden)
        .foregroundStyle(textColor)
        .background(sheetBackground.ignoresSafeArea())
        .preferredColorScheme(themeMode == .system ? nil : (isNight ? .dark : .light))
        .presentationDetents([.height(382), .large])
        .presentationDragIndicator(.visible)
        .confirmationDialog("Reset Your Mix?", isPresented: $showResetConfirm, titleVisibility: .visible) {
            Button("Reset Taste", role: .destructive) {
                onResetTaste()
                onSelectionHaptic()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This clears your personalized prompt preferences and recent history.")
        }
    }

    private var footerText: String {
        if totalRulings == 0 {
            return "0 rulings · Offline · Data Not Collected"
        }
        return "\(totalRulings) rulings · \(yesPercent)% Hard Yes · Mostly \(topCategory)"
    }

    private var versionText: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "v\(version) (\(build))"
    }

    private var textColor: Color {
        isNight ? Color(hex: 0xF8FAFC) : Color(hex: 0x27221D)
    }

    private var accentText: Color {
        activePalette.textAccent(isNight: isNight)
    }

    private var switchTint: Color {
        let skin = isNight ? nightSkin : daySkin
        return skin == .pearl ? SkinPalette.palette(for: .obsidian).ambientColor : activePalette.ambientColor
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
