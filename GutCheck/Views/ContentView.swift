import SwiftUI

struct ContentView: View {
    @AppStorage("themeMode") private var themeModeRaw: String = ThemeMode.auto.rawValue
    @AppStorage("dayBallSkin") private var daySkinRaw: String = BallSkin.obsidian.rawValue
    @AppStorage("nightBallSkin") private var nightSkinRaw: String = BallSkin.obsidian.rawValue
    @AppStorage("seasonLayer") private var seasonRaw: String = SeasonLayer.snow.rawValue
    @AppStorage("shakeEnabled") private var shakeEnabled: Bool = true
    @AppStorage("hapticsEnabled") private var hapticsEnabled: Bool = true
    @AppStorage("totalRulings") private var totalRulings: Int = 0
    @AppStorage("yesRulings") private var yesRulings: Int = 0
    @AppStorage("hasOpenedBefore") private var hasOpenedBefore: Bool = false

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

    @StateObject private var store = GutCheckStore()

    @FocusState private var isAskFocused: Bool
    @State private var showGhostCaret: Bool = true
    @State private var caretOpacity: Double = 0.0
    @State private var isSettingsOpen: Bool = false
    @State private var shareImageItem: ShareImagePayload? = nil

    private struct ShareImagePayload: Identifiable {
        let id = UUID()
        let image: UIImage
    }

    private var themeMode: ThemeMode {
        get { ThemeMode(rawValue: themeModeRaw) ?? .auto }
        nonmutating set { themeModeRaw = newValue.rawValue }
    }

    private var isNight: Bool { themeMode.resolvedIsNight() }
    private var daySkin: BallSkin { BallSkin(rawValue: daySkinRaw) ?? .obsidian }
    private var nightSkin: BallSkin { BallSkin(rawValue: nightSkinRaw) ?? .obsidian }
    private var activeSkin: BallSkin { isNight ? nightSkin : daySkin }
    private var season: SeasonLayer { SeasonLayer(rawValue: seasonRaw) ?? .snow }

    var body: some View {
        GeometryReader { geo in
            let isUnfoldedDuo = geo.size.width > 540
            let isPocketCover = geo.size.width < 320

            ZStack {
                backdropView.ignoresSafeArea()
                StarsBackdropView(isNight: isNight).ignoresSafeArea()
                ParticlesCanvasView(
                    season: season,
                    isActive: store.particlesActive && scenePhase == .active && !ProcessInfo.processInfo.isLowPowerModeEnabled,
                    reduceMotion: systemReduceMotion,
                    gustTrigger: store.gustTrigger
                )
                .ignoresSafeArea()

                if isUnfoldedDuo {
                    unfoldedDuoLayout(geo: geo)
                } else if isPocketCover {
                    pocketCoverLayout(geo: geo)
                } else {
                    standardPhoneLayout(geo: geo)
                }
            }
        }
        .preferredColorScheme(isNight ? .dark : .light)
        .sheet(isPresented: $isSettingsOpen) {
            SettingsSheetView(
                themeMode: Binding(get: { themeMode }, set: { themeModeRaw = $0.rawValue }),
                daySkin: Binding(get: { daySkin }, set: { daySkinRaw = $0.rawValue }),
                nightSkin: Binding(get: { nightSkin }, set: { nightSkinRaw = $0.rawValue }),
                season: Binding(get: { season }, set: { seasonRaw = $0.rawValue }),
                shakeEnabled: $shakeEnabled,
                hapticsEnabled: $hapticsEnabled,
                isNight: isNight,
                totalRulings: totalRulings,
                yesCount: yesRulings,
                topCategory: store.content.topCategoryLabel(),
                onResetTaste: { store.content.resetTaste() },
                onSelectionHaptic: { store.haptics.playSelection() }
            )
        }
        .sheet(item: $shareImageItem) { payload in
            ShareSheetPresenter(items: [payload.image])
        }
        .onAppear {
            var opened = hasOpenedBefore
            store.start(hasOpenedBefore: &opened, shakeEnabled: shakeEnabled, hapticsEnabled: hapticsEnabled)
            hasOpenedBefore = opened
            runCaretFadeCue()
        }
        .onDisappear {
            store.stop()
        }
        .onChange(of: shakeEnabled) { _, val in store.shakeDetector.isEnabled = val }
        .onChange(of: hapticsEnabled) { _, val in store.haptics.isEnabled = val }
        .onChange(of: isAskFocused) { _, _ in store.updateSuppression(focused: isAskFocused, settingsOpen: isSettingsOpen) }
        .onChange(of: isSettingsOpen) { _, _ in store.updateSuppression(focused: isAskFocused, settingsOpen: isSettingsOpen) }
        .onChange(of: store.isRolling) { _, _ in store.updateSuppression(focused: isAskFocused, settingsOpen: isSettingsOpen) }
        .onChange(of: store.isTableFlat) { _, _ in store.updateSuppression(focused: isAskFocused, settingsOpen: isSettingsOpen) }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                store.haptics.prepare()
                store.shakeDetector.start()
                store.wakeParticles()
            } else {
                store.shakeDetector.stop()
            }
        }
    }

    // MARK: - Standard Single-Screen iPhone Layout
    private func standardPhoneLayout(geo: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            HStack {
                wordmark
                Spacer()
                topActionChips
            }
            .padding(.horizontal, 22)
            .padding(.top, 8)

            promptSlot(centered: true)
                .frame(height: 112)
                .padding(.horizontal, 26)

            Spacer(minLength: 4)

            heroBall
                .scaleEffect(isAskFocused ? 0.78 : 1.0)
                .offset(y: isAskFocused ? -18 : 0)
                .animation(.spring(response: 0.34, dampingFraction: 0.80), value: isAskFocused)

            Spacer(minLength: 10)

            VStack(spacing: 12) {
                escalationRow
                primaryRollButton
                modeTogglePill
            }
            .padding(.horizontal, 22)
            .padding(.bottom, max(geo.safeAreaInsets.bottom, 12))
            .opacity(isAskFocused ? 0.45 : 1.0)
            .animation(.easeOut(duration: 0.22), value: isAskFocused)
        }
    }

    // MARK: - Unfolded Duo Layout (Crease-Safe Left/Right Split)
    private func unfoldedDuoLayout(geo: GeometryProxy) -> some View {
        HStack(spacing: 0) {
            // Left Half: Brand + Prompt + Keyboard-safe Mode Toggle
            VStack(alignment: .leading, spacing: 0) {
                wordmark
                Spacer()
                promptSlot(centered: false)
                Spacer()
                modeTogglePill
                    .frame(maxWidth: 260)
                    .opacity(isAskFocused ? 0.18 : 1.0)
                    .allowsHitTesting(!isAskFocused)
                    .animation(.easeOut(duration: 0.20), value: isAskFocused)
            }
            .padding(.horizontal, 30)
            .padding(.vertical, max(geo.safeAreaInsets.bottom, 22))
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Right Half: Top Chips + Hero Ball (Off the Hinge) + SHAKE OR TAP
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    topActionChips
                }
                Spacer()
                heroBall
                Spacer()
                VStack(spacing: 10) {
                    escalationRow
                    primaryRollButton
                        .frame(maxWidth: 256)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, max(geo.safeAreaInsets.bottom, 22))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: - Pocket Cover Layout (Button-Free Larger Sphere)
    private func pocketCoverLayout(geo: GeometryProxy) -> some View {
        VStack {
            wordmark
                .padding(.top, 10)
            Spacer()
            heroBall
                .scaleEffect(0.88)
            Spacer()
            Text("TAP OR SHAKE")
                .font(.system(size: 10.5, weight: .bold))
                .tracking(1.6)
                .foregroundColor(isNight ? Color(hex: 0xBFDBFE).opacity(0.46) : Color(hex: 0x27221D).opacity(0.42))
                .padding(.bottom, max(geo.safeAreaInsets.bottom, 14))
        }
    }

    // MARK: - Shared Components
    private var wordmark: some View {
        Text("TRUST THE BALL")
            .font(BrandFont.wordmark(size: 14.5))
            .tracking(2.2)
            .foregroundColor(isNight ? Color(hex: 0xF4F4F6) : Color(hex: 0x27221D))
    }

    private var heroBall: some View {
        BallSphereView(
            skin: activeSkin,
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
            onTap: {
                isAskFocused = false
                performRoll()
            }
        )
    }

    private var topActionChips: some View {
        HStack(spacing: 7) {
            Button {
                openShare()
            } label: {
                HStack(spacing: store.doneSeries ? 0 : 5) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 12, weight: .bold))
                    if !store.doneSeries {
                        Text("Share")
                            .font(.system(size: 11, weight: .bold))
                    }
                }
                .foregroundColor(shareForeground)
                .frame(width: store.doneSeries ? 32 : 74, height: 30)
                .background(shareBackground)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(shareBorder, lineWidth: 1))
                .shadow(color: (store.doneSeries && isNight) ? Color(hex: 0x60A5FA).opacity(0.45) : .clear, radius: 12)
                .animation(.spring(response: 0.55, dampingFraction: 0.78), value: store.doneSeries)
            }
            .frame(width: store.doneSeries ? 44 : 78, height: 44)
            .contentShape(Rectangle())
            .opacity(store.canShare ? 1 : 0)
            .allowsHitTesting(store.canShare)
            .accessibilityLabel("Share ruling")

            Button {
                isAskFocused = false
                isSettingsOpen = true
                store.haptics.playSelection()
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(isNight ? Color(hex: 0xF8FAFC).opacity(0.88) : Color(hex: 0x27221D).opacity(0.76))
                    .frame(width: 30, height: 30)
                    .background(topChipFill)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(topChipBorder, lineWidth: 1))
            }
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
            .accessibilityLabel("Settings")
        }
    }

    private func promptSlot(centered: Bool) -> some View {
        ZStack(alignment: centered ? .center : .leading) {
            if store.mode == .classic {
                ZStack(alignment: centered ? .center : .leading) {
                    if store.customQuestion.isEmpty && !isAskFocused {
                        HStack(spacing: 3) {
                            Text("Ask anything...")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(isNight ? Color(hex: 0xE2E8F0).opacity(0.50) : Color(hex: 0x27221D).opacity(0.50))
                            if showGhostCaret {
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(isNight ? Color(hex: 0x93C5FD).opacity(0.85) : Color(hex: 0x27221D).opacity(0.62))
                                    .frame(width: 1.75, height: 19)
                                    .opacity(caretOpacity)
                            }
                        }
                        .allowsHitTesting(false)
                    }

                    TextField("", text: $store.customQuestion, axis: .vertical)
                        .font(.system(size: 18, weight: .bold))
                        .multilineTextAlignment(centered ? .center : .leading)
                        .lineLimit(1...2)
                        .foregroundColor(isNight ? Color(hex: 0xF8FAFC) : Color(hex: 0x141416))
                        .tint(isNight ? Color(hex: 0x93C5FD) : Color(hex: 0x27221D))
                        .focused($isAskFocused)
                        .submitLabel(.go)
                        .onChange(of: store.customQuestion) { _, newValue in
                            if newValue.count > 80 {
                                store.customQuestion = String(newValue.prefix(80))
                            }
                        }
                        .onSubmit {
                            isAskFocused = false
                            performRoll()
                        }
                }
            } else {
                VStack(alignment: centered ? .center : .leading, spacing: 7) {
                    HStack(spacing: 5) {
                        Menu {
                            Button {
                                store.categoryFilter = nil
                                store.advancePrompt(userSkipped: false)
                            } label: {
                                Label("Auto (Smart Mix)", systemImage: store.categoryFilter == nil ? "checkmark" : "")
                            }
                            ForEach(PromptCategory.allCases) { cat in
                                Button {
                                    store.categoryFilter = cat
                                    store.advancePrompt(userSkipped: false)
                                } label: {
                                    Label(cat.menuTitle, systemImage: store.categoryFilter == cat ? "checkmark" : "")
                                }
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text(store.currentPrompt?.category.label ?? "NIGHT OUT")
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 10, weight: .bold))
                            }
                            .font(.system(size: 13, weight: .heavy))
                            .tracking(1.3)
                            .foregroundColor(isNight ? Color(hex: 0x93C5FD) : Color(hex: 0x52525B))
                        }

                        Text("·").opacity(0.35)

                        Button {
                            store.advancePrompt(userSkipped: true)
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(isNight ? Color(hex: 0x93C5FD) : Color(hex: 0x52525B))
                        }
                        .accessibilityLabel("Next question")
                    }

                    Text(store.currentPrompt?.question ?? "Should we go to the next spot?")
                        .font(.system(size: 19, weight: .bold))
                        .multilineTextAlignment(centered ? .center : .leading)
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                        .foregroundColor(isNight ? Color(hex: 0xF8FAFC) : Color(hex: 0x141416))
                        .onTapGesture {
                            store.advancePrompt(userSkipped: true)
                        }
                }
            }
        }
    }

    private var escalationRow: some View {
        Group {
            if store.doneSingle {
                Button("↻ BEST 2 OUT OF 3?") {
                    store.seriesTarget = 3
                    store.haptics.playSelection()
                }
                .buttonStyle(QuietActionStyle(isNight: isNight))
            } else if store.doneSeries {
                Button("SEND RULING ↑") {
                    openShare()
                }
                .buttonStyle(QuietActionStyle(isNight: isNight))
            } else if store.rolls.count == 3 && store.seriesTarget == 3 {
                let ys = store.rolls.filter { $0.polarity == .yes }.count
                let nearMiss = (ys == 2 || ys == 1)
                Button(nearMiss ? "↻ SO CLOSE · BEST OF 5?" : "↻ PUSH TO BEST OF 5") {
                    store.seriesTarget = 5
                    store.haptics.playSelection()
                }
                .buttonStyle(QuietActionStyle(isNight: isNight))
            } else {
                Color.clear.frame(height: 24)
            }
        }
        .frame(height: 24)
    }

    private var primaryRollButton: some View {
        Button {
            isAskFocused = false
            performRoll()
        } label: {
            Text(primaryButtonTitle)
                .font(.system(size: 14, weight: .bold))
                .tracking(0.6)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(primaryButtonBackground)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(isNight ? Color(hex: 0x93C5FD).opacity(0.34) : .clear, lineWidth: 1))
                .shadow(color: .black.opacity(isNight ? 0.42 : 0.22), radius: 14, y: 6)
        }
        .buttonStyle(.plain)
    }

    private var modeTogglePill: some View {
        HStack(spacing: 0) {
            ForEach(AppMode.allCases) { item in
                let active = store.mode == item
                Button {
                    isAskFocused = false
                    store.switchMode(to: item)
                } label: {
                    Text(item.title)
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(modeTextColor(active: active))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background {
                            if active {
                                Capsule()
                                    .fill(activeThumbFill)
                                    .shadow(color: .black.opacity(isNight ? 0.32 : 0.12), radius: 3, y: 1)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(modeTrackFill)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(modeTrackBorder, lineWidth: 1))
    }

    private var primaryButtonTitle: String {
        if store.isTiedFinal { return "DECIDING ROLL" }
        if store.doneSeries && store.mode == .feelingLucky { return "ANOTHER ONE" }
        return "SHAKE OR TAP"
    }

    // MARK: - Actions
    private func performRoll() {
        store.triggerRoll(reduceMotion: systemReduceMotion) { drawn in
            totalRulings += 1
            if drawn.polarity == .yes { yesRulings += 1 }
        }
    }

    private func openShare() {
        guard let verdict = store.currentVerdict else { return }
        if store.mode == .feelingLucky, let prompt = store.currentPrompt {
            store.content.recordPromptRoll(category: prompt.category, isSeriesOrShare: true)
        }
        let ctx: String? = store.mode == .classic
            ? (store.customQuestion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : store.customQuestion)
            : store.currentPrompt?.question

        if let image = ShareCardRenderer.renderImage(
            mode: store.mode,
            contextQuestion: ctx,
            verdict: verdict,
            rolls: store.rolls,
            seriesTarget: store.seriesTarget,
            skin: activeSkin,
            isNight: isNight,
            season: season
        ) {
            shareImageItem = ShareImagePayload(image: image)
        }
    }

    private func runCaretFadeCue() {
        Task { @MainActor in
            for _ in 0..<3 {
                withAnimation(.easeInOut(duration: 0.45)) { caretOpacity = 1.0 }
                try? await Task.sleep(nanoseconds: 900_000_000)
                withAnimation(.easeInOut(duration: 0.45)) { caretOpacity = 0.14 }
                try? await Task.sleep(nanoseconds: 700_000_000)
            }
            withAnimation(.easeOut(duration: 1.2)) { caretOpacity = 0.0 }
            try? await Task.sleep(nanoseconds: 1_250_000_000)
            showGhostCaret = false
        }
    }

    // MARK: - Temperature-Matched Styles
    private var backdropView: some View {
        Group {
            if isNight {
                RadialGradient(colors: [Color(hex: 0x172038), Color(hex: 0x0B1020), Color(hex: 0x060913)], center: UnitPoint(x: 0.5, y: 0.22), startRadius: 20, endRadius: 560)
            } else {
                RadialGradient(colors: [.white, Color(hex: 0xF6F5F1), Color(hex: 0xEBE8DF)], center: UnitPoint(x: 0.5, y: 0.48), startRadius: 40, endRadius: 540)
            }
        }
    }

    private var topChipFill: AnyShapeStyle {
        isNight
            ? AnyShapeStyle(LinearGradient(colors: [Color(hex: 0x2A3C66).opacity(0.55), Color(hex: 0x16213A).opacity(0.62)], startPoint: .top, endPoint: .bottom))
            : AnyShapeStyle(Color(hex: 0xFFFDF9).opacity(0.86))
    }

    private var topChipBorder: Color {
        isNight ? Color(hex: 0x93C5FD).opacity(0.22) : Color(hex: 0x27221D).opacity(0.10)
    }

    private var shareForeground: Color {
        if store.doneSeries { return .white }
        return isNight ? Color(hex: 0xF8FAFC) : Color(hex: 0x18181B)
    }

    private var shareBackground: AnyShapeStyle {
        if store.doneSeries && isNight {
            return AnyShapeStyle(LinearGradient(colors: [Color(hex: 0x3B82F6).opacity(0.62), Color(hex: 0x1E3A8A).opacity(0.78)], startPoint: .top, endPoint: .bottom))
        }
        if store.doneSeries { return AnyShapeStyle(Color(hex: 0x27221D)) }
        return topChipFill
    }

    private var shareBorder: Color {
        if store.doneSeries && isNight { return Color(hex: 0xBAE6FD).opacity(0.72) }
        if store.doneSeries { return .clear }
        return topChipBorder
    }

    private var primaryButtonBackground: LinearGradient {
        isNight
            ? LinearGradient(colors: [Color(hex: 0x2A3C66).opacity(0.82), Color(hex: 0x16213A).opacity(0.90)], startPoint: .top, endPoint: .bottom)
            : LinearGradient(colors: [Color(hex: 0x27221D), Color(hex: 0x15120F)], startPoint: .top, endPoint: .bottom)
    }

    private var modeTrackFill: Color {
        isNight ? Color(hex: 0x0A0F1E).opacity(0.56) : Color(hex: 0xE6E2D8)
    }

    private var modeTrackBorder: Color {
        isNight ? Color(hex: 0x93C5FD).opacity(0.10) : Color(hex: 0x27221D).opacity(0.07)
    }

    private var activeThumbFill: AnyShapeStyle {
        isNight
            ? AnyShapeStyle(LinearGradient(colors: [Color(hex: 0x2A3C66).opacity(0.62), Color(hex: 0x16213A).opacity(0.68)], startPoint: .top, endPoint: .bottom))
            : AnyShapeStyle(Color(hex: 0xFFFDF9))
    }

    private func modeTextColor(active: Bool) -> Color {
        if isNight {
            return active ? Color(hex: 0xF8FAFC).opacity(0.96) : Color(hex: 0xE2E8F0).opacity(0.74)
        }
        return active ? Color(hex: 0x221D18) : Color(hex: 0x6B645C)
    }
}

private struct QuietActionStyle: ButtonStyle {
    let isNight: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12.5, weight: .bold))
            .tracking(0.8)
            .foregroundColor(isNight ? Color(hex: 0x93C5FD) : Color(hex: 0x52525B))
            .opacity(configuration.isPressed ? 0.65 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
    }
}
