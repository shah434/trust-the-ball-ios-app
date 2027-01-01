import SwiftUI

struct ContentView: View {
    @AppStorage("themeMode") private var themeMode: ThemeMode = .system
    @AppStorage("dayBallSkin") private var daySkin: BallSkin = .obsidian
    @AppStorage("nightBallSkin") private var nightSkin: BallSkin = .pearl
    @AppStorage("seasonLayer") private var season: SeasonLayer = .snow
    @AppStorage("shakeEnabled") private var shakeEnabled: Bool = true
    @AppStorage("hapticsEnabled") private var hapticsEnabled: Bool = true
    @AppStorage("totalRulings") private var totalRulings: Int = 0
    @AppStorage("yesRulings") private var yesRulings: Int = 0
    @AppStorage("hasOpenedBefore") private var hasOpenedBefore: Bool = false

    @Environment(\.colorScheme) private var systemColorScheme
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

    @State private var store = TrustTheBallStore()

    @FocusState private var isAskFocused: Bool
    @State private var showGhostCaret: Bool = true
    @State private var caretOpacity: Double = 0.0
    @State private var isSettingsOpen: Bool = false
    @State private var shareImageItem: ShareImagePayload? = nil
    @State private var ambientPulse: Bool = false
    @State private var isLowPowerMode: Bool = ProcessInfo.processInfo.isLowPowerModeEnabled
    @State private var modeDragOffset: CGFloat = 0
    @Namespace private var modeSwitchNS

    private struct ShareImagePayload: Identifiable {
        let id = UUID()
        let image: UIImage
    }

    private var isNight: Bool { themeMode.resolvedIsNight(systemIsDark: systemColorScheme == .dark) }
    private var activeSkin: BallSkin { isNight ? nightSkin : daySkin }
    private var effectsActive: Bool { store.particlesActive && scenePhase == .active && !isLowPowerMode }
    private var shouldPulseAmbient: Bool { effectsActive && !systemReduceMotion }

    var body: some View {
        GeometryReader { geo in
            let isUnfoldedDuo = geo.size.width > 540
            let isPocketCover = geo.size.width < 320

            ZStack {
                backdropView.ignoresSafeArea()
                ambientLightLayer(isUnfoldedDuo: isUnfoldedDuo, width: geo.size.width).ignoresSafeArea()
                if isNight {
                    StarsBackdropView(isNight: true)
                        .ignoresSafeArea()
                        .transition(.opacity)
                }
                ParticlesCanvasView(
                    season: season,
                    isActive: effectsActive,
                    reduceMotion: systemReduceMotion,
                    gustTrigger: store.gustTrigger
                )
                .ignoresSafeArea()

                if isAskFocused {
                    Color.clear
                        .contentShape(Rectangle())
                        .ignoresSafeArea()
                        .onTapGesture {
                            isAskFocused = false
                        }
                }

                if isUnfoldedDuo {
                    unfoldedDuoLayout(geo: geo)
                } else if isPocketCover {
                    pocketCoverLayout(geo: geo)
                } else {
                    standardPhoneLayout(geo: geo)
                }
            }
        }
        .preferredColorScheme(themeMode == .system ? nil : (isNight ? .dark : .light))
        .sheet(isPresented: $isSettingsOpen) {
            SettingsSheetView(
                themeMode: $themeMode,
                daySkin: $daySkin,
                nightSkin: $nightSkin,
                season: $season,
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
            store.reduceMotion = systemReduceMotion
            store.start(hasOpenedBefore: &opened, shakeEnabled: shakeEnabled, hapticsEnabled: hapticsEnabled)
            hasOpenedBefore = opened
            syncAmbientPulse()
        }
        .task {
            await runCaretFadeCue()
        }
        .onDisappear {
            store.stop()
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange)) { _ in
            isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
        }
        .onChange(of: systemReduceMotion) { _, val in
            store.reduceMotion = val
            syncAmbientPulse()
        }
        .onChange(of: shouldPulseAmbient) { _, _ in
            syncAmbientPulse()
        }
        .onChange(of: shakeEnabled) { _, val in store.shakeDetector.isEnabled = val }
        .onChange(of: hapticsEnabled) { _, val in store.haptics.isEnabled = val }
        .onChange(of: isAskFocused) { _, _ in store.updateSuppression(focused: isAskFocused, settingsOpen: isSettingsOpen) }
        .onChange(of: isSettingsOpen) { _, _ in store.updateSuppression(focused: isAskFocused, settingsOpen: isSettingsOpen) }
        .onChange(of: store.isRolling) { _, _ in store.updateSuppression(focused: isAskFocused, settingsOpen: isSettingsOpen) }
        .onChange(of: store.isTableFlat) { _, _ in store.updateSuppression(focused: isAskFocused, settingsOpen: isSettingsOpen) }
        .animation(.easeInOut(duration: 0.35), value: isNight)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                store.haptics.prepare()
                store.resumeMotion()
            } else {
                store.pauseMotion()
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

            Spacer(minLength: 16)

            promptSlot(centered: true)
                .frame(minHeight: 68)
                .padding(.horizontal, 26)

            Spacer(minLength: 6)
                .frame(maxHeight: 18)

            heroBall
                .scaleEffect(isAskFocused ? 0.78 : 1.0)
                .offset(y: isAskFocused ? -18 : 0)
                .animation(.spring(response: 0.34, dampingFraction: 0.80), value: isAskFocused)

            Spacer(minLength: 14)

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
                .font(.system(size: 11, weight: .bold))
                .tracking(1.6)
                .foregroundStyle(isNight ? Color(hex: 0xBFDBFE).opacity(0.46) : Color(hex: 0x27221D).opacity(0.42))
                .padding(.bottom, max(geo.safeAreaInsets.bottom, 14))
        }
    }

    // MARK: - Shared Components
    private var wordmark: some View {
        Text("TRUST THE BALL")
            .font(BrandFont.wordmark(size: 18))
            .tracking(2.4)
            .foregroundStyle(isNight ? Color(hex: 0xF4F4F6) : Color(hex: 0x27221D))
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
            isTiedFinal: store.isTiedFinal,
            tilt: store.tilt,
            rollWobbleAngle: store.rollWobbleAngle,
            rollWobbleY: store.rollWobbleY,
            rollScale: store.rollScale,
            shellSpinAngle: store.shellSpinAngle,
            reduceMotion: systemReduceMotion,
            isActive: effectsActive,
            onChargeTick: { progress in
                store.haptics.playChargeTick(progress: progress)
            },
            onChargedTap: { power in
                isAskFocused = false
                performRoll(chargePower: power)
            },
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
                HStack(spacing: 5) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 12, weight: .bold))
                    Text("Share")
                        .font(.caption.weight(.bold))
                }
                .foregroundStyle(isNight ? Color(hex: 0xF8FAFC) : Color(hex: 0x18181B))
                .frame(width: 74, height: 30)
                .background {
                    ZStack {
                        Capsule().fill(.ultraThinMaterial)
                        Capsule().fill(topChipFill)
                    }
                }
                .clipShape(Capsule())
                .overlay(Capsule().stroke(topChipBorder, lineWidth: 1))
                .shadow(color: .black.opacity(isNight ? 0.28 : 0.06), radius: 8, y: 3)
            }
            .frame(width: 78, height: 44)
            .contentShape(Rectangle())
            .opacity(store.canShare ? 1 : 0)
            .allowsHitTesting(store.canShare)
            .accessibilityLabel("Share outcome")
            .dynamicTypeSize(...DynamicTypeSize.large)

            Button {
                isAskFocused = false
                isSettingsOpen = true
                store.haptics.playSelection()
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(isNight ? Color(hex: 0xF8FAFC).opacity(0.88) : Color(hex: 0x27221D).opacity(0.76))
                    .frame(width: 30, height: 30)
                    .background {
                        ZStack {
                            Circle().fill(.ultraThinMaterial)
                            Circle().fill(topChipFill)
                        }
                    }
                    .clipShape(Circle())
                    .overlay(Circle().stroke(topChipBorder, lineWidth: 1))
                    .shadow(color: .black.opacity(isNight ? 0.28 : 0.06), radius: 8, y: 3)
            }
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
            .accessibilityLabel("Settings")
        }
    }

    private func promptSlot(centered: Bool) -> some View {
        ZStack(alignment: centered ? .center : .leading) {
            // Keep both mounted so switching modes never allocates/tears down UITextView
            ZStack(alignment: centered ? .center : .leading) {
                if store.customQuestion.isEmpty && !isAskFocused {
                    HStack(spacing: 3) {
                        Text("Ask anything...")
                            .font(.custom("AvenirNext-DemiBold", size: 22, relativeTo: .title2))
                            .foregroundStyle(isNight ? Color(hex: 0xE2E8F0).opacity(0.38) : Color(hex: 0x27221D).opacity(0.34))
                        if showGhostCaret {
                            RoundedRectangle(cornerRadius: 1)
                                .fill(isNight ? Color(hex: 0x93C5FD).opacity(0.75) : Color(hex: 0x27221D).opacity(0.45))
                                .frame(width: 1.75, height: 22)
                                .opacity(caretOpacity)
                        }
                    }
                    .allowsHitTesting(false)
                }

                TextField("", text: $store.customQuestion, axis: .vertical)
                    .font(.custom("AvenirNext-Bold", size: 22, relativeTo: .title2))
                    .multilineTextAlignment(centered ? .center : .leading)
                    .lineLimit(1...2)
                    .foregroundStyle(isNight ? Color(hex: 0xF8FAFC) : Color(hex: 0x141416))
                    .tint(isNight ? Color(hex: 0x93C5FD) : Color(hex: 0x27221D))
                    .focused($isAskFocused)
                    .submitLabel(.done)
                    .accessibilityLabel("Ask anything")
                    .accessibilityHint("Enter a yes or no question, then press Done")
                    .onChange(of: store.customQuestion) { _, newValue in
                        let hasNewline = newValue.contains("\n") || newValue.contains("\r")
                        var cleaned = newValue
                            .replacingOccurrences(of: "\r\n", with: " ")
                            .replacingOccurrences(of: "\n", with: "")
                            .replacingOccurrences(of: "\r", with: "")
                        if cleaned.count > 60 {
                            cleaned = String(cleaned.prefix(60))
                        }
                        if cleaned != newValue {
                            store.customQuestion = cleaned
                        }
                        if hasNewline {
                            isAskFocused = false
                        }
                    }
                    .onSubmit {
                        isAskFocused = false
                    }
            }
            .opacity(store.mode == .classic ? 1 : 0)
            .allowsHitTesting(store.mode == .classic)
            .accessibilityHidden(store.mode != .classic)

            VStack(alignment: centered ? .center : .leading, spacing: 6) {
                    HStack(spacing: 4) {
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
                                    .font(.caption.weight(.bold))
                            }
                            .font(.subheadline.weight(.heavy))
                            .tracking(1.4)
                            .foregroundStyle(isNight ? Color(hex: 0x93C5FD) : Color(hex: 0x52525B))
                            .padding(.vertical, 3)
                            .padding(.horizontal, 4)
                            .contentShape(Rectangle())
                        }
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)

                        Text("·")
                            .opacity(0.35)
                            .accessibilityHidden(true)

                        Button {
                            store.advancePrompt(userSkipped: true)
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundStyle(isNight ? Color(hex: 0x93C5FD) : Color(hex: 0x52525B))
                                .frame(width: 28, height: 28)
                                .contentShape(Rectangle())
                        }
                        .accessibilityLabel("Next question")
                    }

                    Button {
                        store.advancePrompt(userSkipped: true)
                    } label: {
                        Text(store.currentPrompt?.question ?? "Should we go to the next spot?")
                            .font(.custom("AvenirNext-Bold", size: 22, relativeTo: .title2))
                            .multilineTextAlignment(centered ? .center : .leading)
                            .lineLimit(3)
                            .minimumScaleFactor(0.75)
                            .foregroundStyle(isNight ? Color(hex: 0xF8FAFC) : Color(hex: 0x141416))
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Double tap for next question")
            }
            .opacity(store.mode == .feelingLucky ? 1 : 0)
            .allowsHitTesting(store.mode == .feelingLucky)
            .accessibilityHidden(store.mode != .feelingLucky)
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
            } else if store.rolls.count == 3 && store.seriesTarget == 3 {
                let ys = store.rolls.filter { $0.polarity == .yes }.count
                let nearMiss = (ys == 2 || ys == 1)
                Button(nearMiss ? "↻ SO CLOSE · BEST OF 5?" : "↻ PUSH TO BEST OF 5") {
                    store.seriesTarget = 5
                    store.haptics.playSelection()
                }
                .buttonStyle(QuietActionStyle(isNight: isNight))
            } else if store.doneSeries {
                Button("SEND OUTCOME ↑") {
                    openShare()
                }
                .buttonStyle(QuietActionStyle(isNight: isNight))
            } else {
                Color.clear.frame(height: 30)
            }
        }
        .frame(height: 30)
    }

    private var primaryRollButton: some View {
        let palette = SkinPalette.palette(for: activeSkin)
        let isPearl = activeSkin == .pearl
        let labelColor: Color = isPearl ? Color(hex: 0x18181B) : .white

        return Button {
            isAskFocused = false
            performRoll()
        } label: {
            Text(primaryButtonTitle)
                .font(.headline.weight(.heavy))
                .tracking(1.0)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(labelColor)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background {
                    ZStack {
                        Capsule()
                            .fill(.ultraThinMaterial)
                        Capsule()
                            .fill(primaryButtonBackground)
                        // Top glass specular sheen + bottom inner rim depth
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(isPearl ? 0.48 : (isNight ? 0.22 : 0.28)),
                                        .clear,
                                        .black.opacity(isPearl ? 0.08 : 0.22)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    }
                }
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(
                        LinearGradient(
                            colors: isPearl
                                ? [Color(hex: 0x94A3B8).opacity(0.45), Color(hex: 0x9E988E).opacity(0.35)]
                                : [palette.trimColor.opacity(0.36), palette.trimColor.opacity(0.14)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1.25
                    )
                )
        }
        .buttonStyle(
            TactileGlassButtonStyle(
                shadowColor: isNight ? .black.opacity(0.45) : palette.deep.opacity(0.28),
                onPressDown: { store.haptics.playPress() }
            )
        )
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
                        .font(.subheadline.weight(.bold))
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .foregroundStyle(modeTextColor(active: active))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9.5)
                        .contentShape(Capsule())
                        .background {
                            if active {
                                Capsule()
                                    .fill(activeThumbFill)
                                    .shadow(color: .black.opacity(isNight ? 0.32 : 0.12), radius: 3, y: 1)
                                    .matchedGeometryEffect(id: "modeThumb", in: modeSwitchNS)
                                    .offset(x: modeDragOffset)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background {
            ZStack {
                Capsule().fill(.ultraThinMaterial)
                Capsule().fill(modeTrackFill)
            }
        }
        .clipShape(Capsule())
        .overlay(Capsule().stroke(modeTrackBorder, lineWidth: 1))
        .animation(.spring(response: 0.22, dampingFraction: 0.82), value: store.mode)
        .simultaneousGesture(
            DragGesture(minimumDistance: 14)
                .onChanged { value in
                    let dx = value.translation.width
                    if store.mode == .classic {
                        modeDragOffset = min(max(dx, 0), 120)
                    } else {
                        modeDragOffset = max(min(dx, 0), -120)
                    }
                }
                .onEnded { value in
                    let dx = value.translation.width
                    let predicted = value.predictedEndTranslation.width
                    withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                        modeDragOffset = 0
                    }
                    if store.mode == .classic && (dx > 28 || predicted > 44) {
                        isAskFocused = false
                        store.switchMode(to: .feelingLucky)
                    } else if store.mode == .feelingLucky && (dx < -28 || predicted < -44) {
                        isAskFocused = false
                        store.switchMode(to: .classic)
                    }
                }
        )
    }

    private var primaryButtonTitle: String {
        if store.isTiedFinal { return "DECIDING ROLL" }
        if store.doneSeries && store.mode == .feelingLucky { return "ANOTHER ONE" }
        return "SHAKE OR TAP"
    }

    // MARK: - Actions
    private func performRoll(chargePower: Double = 0) {
        store.triggerRoll(reduceMotion: systemReduceMotion, chargePower: chargePower) { drawn in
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

    @MainActor
    private func runCaretFadeCue() async {
        guard showGhostCaret else { return }
        for _ in 0..<3 {
            withAnimation(.easeInOut(duration: 0.45)) { caretOpacity = 1.0 }
            try? await Task.sleep(for: .milliseconds(900))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.45)) { caretOpacity = 0.14 }
            try? await Task.sleep(for: .milliseconds(700))
            guard !Task.isCancelled else { return }
        }
        withAnimation(.easeOut(duration: 1.2)) { caretOpacity = 0.0 }
        try? await Task.sleep(for: .milliseconds(1250))
        guard !Task.isCancelled else { return }
        showGhostCaret = false
    }

    private func syncAmbientPulse() {
        if shouldPulseAmbient {
            withAnimation(.easeInOut(duration: 4.5).repeatForever(autoreverses: true)) {
                ambientPulse = true
            }
        } else {
            withAnimation(.easeOut(duration: 0.25)) {
                ambientPulse = false
            }
        }
    }

    // MARK: - Temperature-Matched Styles
    private var backdropView: some View {
        Group {
            if isNight {
                RadialGradient(colors: [Color(hex: 0x1B294A), Color(hex: 0x0B1020), Color(hex: 0x060913)], center: UnitPoint(x: 0.5, y: 0.48), startRadius: 24, endRadius: 540)
            } else {
                RadialGradient(colors: [.white, Color(hex: 0xF6F5F1), Color(hex: 0xEBE8DF)], center: UnitPoint(x: 0.5, y: 0.48), startRadius: 40, endRadius: 540)
            }
        }
    }

    private func ambientLightLayer(isUnfoldedDuo: Bool, width: CGFloat) -> some View {
        let ambient = SkinPalette.palette(for: activeSkin).ambientColor
        let haloOffsetX: CGFloat = isUnfoldedDuo ? width * 0.25 : 0
        return ZStack {
            RadialGradient(
                colors: [
                    ambient.opacity((isNight ? 0.26 : 0.20) * 0.70),
                    ambient.opacity((isNight ? 0.10 : 0.08) * 0.70),
                    .clear
                ],
                center: UnitPoint(x: isUnfoldedDuo ? 0.75 : 0.5, y: 0.48),
                startRadius: 24,
                endRadius: 420
            )

            Circle()
                .fill(
                    RadialGradient(
                        stops: [
                            .init(color: ambient.opacity((isNight ? 0.30 : 0.22) * 0.70), location: 0.0),
                            .init(color: ambient.opacity((isNight ? 0.18 : 0.13) * 0.70), location: 0.35),
                            .init(color: ambient.opacity((isNight ? 0.06 : 0.04) * 0.70), location: 0.68),
                            .init(color: .clear, location: 1.0)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 210
                    )
                )
                .frame(width: 420, height: 420)
                .scaleEffect(ambientPulse ? 1.06 : 0.95)
                .opacity(ambientPulse ? 0.92 : 0.68)
                .offset(x: haloOffsetX, y: -8)
        }
        .allowsHitTesting(false)
        .animation(.easeInOut(duration: 0.45), value: activeSkin)
    }

    private var topChipFill: AnyShapeStyle {
        isNight
            ? AnyShapeStyle(LinearGradient(colors: [Color.white.opacity(0.14), Color.white.opacity(0.05)], startPoint: .top, endPoint: .bottom))
            : AnyShapeStyle(LinearGradient(colors: [Color.white.opacity(0.68), Color(hex: 0xFFFDF9).opacity(0.42)], startPoint: .top, endPoint: .bottom))
    }

    private var topChipBorder: Color {
        let trim = SkinPalette.palette(for: activeSkin).trimColor
        return isNight ? trim.opacity(0.22) : trim.opacity(0.30)
    }

    private var primaryButtonBackground: LinearGradient {
        let p = SkinPalette.palette(for: activeSkin)
        if activeSkin == .pearl {
            return LinearGradient(
                colors: [p.highlight.opacity(0.92), p.mid.opacity(0.88), p.deep.opacity(0.82)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        return LinearGradient(
            colors: [p.highlight.opacity(0.84), p.mid.opacity(0.90), p.deep.opacity(0.94)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var modeTrackFill: Color {
        isNight ? Color.white.opacity(0.07) : Color.white.opacity(0.42)
    }

    private var modeTrackBorder: Color {
        let trim = SkinPalette.palette(for: activeSkin).trimColor
        return isNight ? trim.opacity(0.18) : trim.opacity(0.26)
    }

    private var activeThumbFill: AnyShapeStyle {
        isNight
            ? AnyShapeStyle(LinearGradient(colors: [Color.white.opacity(0.18), Color.white.opacity(0.08)], startPoint: .top, endPoint: .bottom))
            : AnyShapeStyle(Color.white.opacity(0.88))
    }

    private func modeTextColor(active: Bool) -> Color {
        if isNight {
            return active ? Color(hex: 0xF8FAFC).opacity(0.96) : Color(hex: 0xE2E8F0).opacity(0.74)
        }
        return active ? Color(hex: 0x221D18) : Color(hex: 0x6B645C)
    }
}

private struct TactileGlassButtonStyle: ButtonStyle {
    let shadowColor: Color
    let onPressDown: () -> Void

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .shadow(
                color: shadowColor,
                radius: configuration.isPressed ? 2.5 : 16,
                y: configuration.isPressed ? 1 : 7
            )
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .offset(y: configuration.isPressed ? 4.0 : 0)
            .brightness(configuration.isPressed ? -0.07 : 0)
            .animation(.spring(response: 0.22, dampingFraction: 0.66), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, pressed in
                if pressed {
                    onPressDown()
                }
            }
    }
}

private struct QuietActionStyle: ButtonStyle {
    let isNight: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .bold))
            .tracking(0.9)
            .foregroundColor(isNight ? Color(hex: 0x93C5FD) : Color(hex: 0x52525B))
            .padding(.vertical, 4)
            .padding(.horizontal, 10)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.65 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
    }
}
