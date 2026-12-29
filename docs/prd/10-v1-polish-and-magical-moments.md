# PRD 10 — v1.0.2 Visual Polish, Performance & Magical Moments

- **Status:** Implemented in SwiftUI (`1.0 (2)`), ready for build verification.
- **Scope:** Real-device TestFlight & App Store submission refinements after `1.0 (1)`.

---

## 1. Visual & Material Refinements
- **Dark App Icon (`AppIcon-Dark.png`):** Pearl White sphere on Starry Night (`#0B1020`) backdrop with deep navy porthole and glowing `YES`.
- **Night Mode Default Ball (`BallSkin.pearl`):** Luminous white-to-warm-ivory sphere (`#FFFFFF → #EDEAE3 → #9E988E`) set as the default `nightBallSkin`.
- **3D Rounded Sphere Shading (`BallSphereView.swift`):**
  - Offset primary light source (`UnitPoint(x: 0.30, y: 0.24)`) + outer circumference curvature vignette (`0.68 → 1.0`) + curved glass edge highlights (`trim`) + subtle bottom-right bounce light.
  - Zero hard capsule pill catchlight; zero harsh porthole border ring (`0.04–0.08` whisper rim); zero outer perimeter border stroke (except `showAurora`).
- **Seamless Ground Shadow:** Single 5-stop exponential-fade `RadialGradient` (`startRadius: 0`, `endRadius: 116` inside `240×240`, `scaleEffect(y: 0.18)`) — zero clipped oval edges or `.blur()` passes.
- **Ball-Matched Tactile CTA (`ContentView.swift`):**
  - `SHAKE OR TAP` inherits the active `BallSkin` palette (dark ink label on `.pearl`, white label on all darker skins).
  - Uses `TactileGlassButtonStyle` (`playPress()` on touch-down, `scaleEffect(0.962)`, `y +2.5pt`, compressed shadow, spring release).

---

## 2. Typography & Layout Rhythm
- **Wordmark (`BrandFont.wordmark`):** `AvenirNext-Bold` (`18pt`, `tracking: 2.4`).
- **Prompt (`Ask anything...` / `Feeling Lucky`):** `AvenirNext-DemiBold` / `AvenirNext-Bold` (`22pt`), tightened closer to the sphere (`Spacer(minLength: 16)` above, `maxHeight: 18` below).
- **Porthole:** `296×296` sphere, `206×206` porthole; idle word `25pt` heavy, verdicts `24pt` heavy (`frame(maxWidth: 158)`, `minimumScaleFactor(0.62)`).
- **CTA & Controls:** `SHAKE OR TAP` `18pt` heavy (`56pt` tall); `Classic | Feeling Lucky` `13.5pt` bold; `BEST 2 OUT OF 3?` / `SEND RULING ↑` `15pt` bold (`30pt` height); `NIGHT OUT ⌄` `15.5pt` heavy with expanded tap target (`padding(8/10)` + `36×36` refresh button).

---

## 3. Motion, Haptics & Performance
- **60fps / 120Hz Pipeline:**
  - `TiltState` isolated from `TrustTheBallStore` so 30Hz `CMMotionManager` parallax updates never invalidate `ContentView`.
  - Removed live `.ultraThinMaterial` backdrop blur on `SHAKE OR TAP` and `.blur()` passes on ground shadows.
  - `StarsBackdropView` uses math-based clear zone + `.drawingGroup()` (zero `.mask(.destinationOut)`); `ParticlesCanvasView` runs at `1/60s` with `Canvas(rendersAsynchronously: true)`.
  - `HapticsEngine` pre-allocates and `.prepare()`s all feedback generators.
- **Magical Moments:**
  - **Live Tilt Parallax:** Subtle `±5pt` sheen and `±2.5–4pt` porthole/fluid shift (disabled when `Reduce Motion` is on).
  - **Randomized Roll Physics (`0.52s` / `0.58s` / `0.39s`):** 3 distinct wobbles (`pendulumSlosh`, `deepSubmerge`, `mechanicalDetent`) + 50/50 randomized **Shine Sweep** (`60°–100°` over `duration * 0.88`) or **Slow Roulette Whip** (`360°–480°` spring `0.98s`).
  - **Press-and-Hold Charge:** Holding `> 0.22s` ramps fluid swirl, glow, and accelerating `playChargeTick` haptics.
  - **Expanded Aurora Triggers:** Fires on completed Best-of-3/5, tied `DECIDING ROLL`, charged releases (`> 0.45`), and 3-in-a-row `YES` streaks.
  - **Match-Point & Contextual Idle:** `MATCH POINT` cue on tied finals; `LATE NIGHT.` (`11pm–4am`), `ONE MORE.`, `TRUST IT.`.
- **Effortless Shake (`ShakeDetector.swift`):** `1.35g` axis threshold + `1.55g` 2-sample vector pulse within `0.22s` (`0.75s` cooldown).
- **App Store Compliance (`Info.plist`):** `CFBundleVersion = $(CURRENT_PROJECT_VERSION)` (`2`) and `ITSAppUsesNonExemptEncryption = false`.
