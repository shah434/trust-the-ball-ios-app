# PRD 02 — Design System & Theme Token Contract

- **Goal:** Decouple app logic from visual styling so **any material skin** can be dropped in cleanly (v1.0 ships with our signature default; v1.1 unlocks 4 collectible material skins).
- **Status:** **Locked** — **v1.0 Default:** Dual backdrops (**Warm Paper** + **Starry Night**) with **5 included material skins** (`Obsidian Liquid` default, `Vintage Bakelite`, `Honey Amber`, `Sea-Glass Jade`, `Oxblood & Ivory`), paired separately for Day and Night.

---

## 0. Design Philosophy (North Star for Every Skin)
1. **Lived-In Nostalgia, Never Generic Neon:** Every skin draws from real, warm, everyday objects and classic software people actually held and miss — never dark sci-fi clichés or generic glossy "AI slop."
2. **One Pocket Instrument, Not a Dashboard:** The entire screen behaves like a single physical object (a casing, bezel, or window framing one focal readout and one primary trigger).
3. **Material, Motion & Touch Are One System:** How a skin *looks* dictates how it *feels* — CoreHaptics and spring physics always match the material (e.g., heavy inertia wobble vs. crisp detent).
4. **Readability First (The Dinner-Table Test):** Surface textures and nostalgia never get in the way of a **2–6 word verdict** being readable in half a second from across a table.
5. **Vintage Soul, Modern Ergonomics:** Borrow the materials, warmth, and character of vintage objects — never their cramped hit targets or muddy contrast. Every control stays `≥ 44pt` and runs at 120Hz.
6. **Built for Seasons:** Every skin leaves breathing room so `Snow`, `Fall Leaves`, `Rain`, or `Warm Breeze` feels like natural weather passing over the object without hurting contrast.

## 1. Core Principle: Skin-Agnostic Architecture
Every SwiftUI view reads from an injected `@Environment(\.appTheme)` conforming to `AppTheme`. Views **never** hardcode hex colors, fonts, shadows, or corner radii.

## 2. `AppTheme` Token Contract
| Group | Tokens | Purpose |
|---|---|---|
| **Palette** | `backgroundPrimary`, `surfaceCard`, `surfaceInset`, `textPrimary`, `textSecondary`, `accentPrimary`, `accentMuted`, `borderStroke` | Separates outer casing/backdrop from the inner readout display |
| **Typography** | `displayFont`, `bodyFont`, `monoFont`, `answerTracking`, `usesUppercaseDisplay` | Lets a 1-bit pixel font, Lucida-style sans, or serif swap cleanly |
| **Shape & Depth** | `cardCornerRadius`, `buttonCornerRadius`, `borderWidth`, `shadowStyle` (`soft` vs. `hardOffset`) | Supports both soft beveled glass and hard retro drop shadows |
| **Surface Texture** | `textureOverlay` (`none`, `scanlines`, `dither`, `brushedMetal`, `linen`) | Optional lightweight `Canvas` / pattern layer |
| **Sensory Profile** | `hapticStyle` (`mechanicalClick`, `softDetent`, `springBounce`) | Gives each future material skin its own physical haptic feel (zero audio) |
| **Share Card Palette** | `shareBackground`, `shareAccent`, `shareText` | Keeps exported spoiler-free cards crisp and on-brand |
| **Series Pip Tokens** | `pipYesColor`, `pipNoColor`, `pipEmptyColor` | Color-blind-safe fills paired with `✓` / `✗` symbols for Best-of-3 / Best-of-5 |
| **Particle Tint** | `particleTint` (per `AmbientEffect`) | Ensures `Snow`, `Leaves`, and `Rain` stay visible on both light and dark skins |
| **Zone Tokens (`promptZone` / `verdictZone`)** | Separate surface, padding, and font tokens for the `Prompts` question header vs. the centerpiece verdict readout | Ensures 8–12 word `Prompts` questions never cramp or collide with the big answer or Best-of-3/5 pips |
| **Chrome Slot** | `@ViewBuilder` `chromeDecoration` (optional frame/stage view) | Allows skin-specific framing (e.g., retro window bars, reflections) plus subtle **2–3px gyroscope light glint** on bezel/glass |

## 2.5 Seasonal / Ambient Overlay Layer (Skin-Independent)
An optional ambient weather/season layer (`AmbientEffect`: `none`, `snow`, `fallLeaves`, `rain`, plus optional `warmBreeze` for summer) sits **independently** of any skin so every theme can wear any season:
- **Deterministic Renderer:** Pure `drawParticles(context:size:time:)` function. Live screens pass `TimelineView` time; the Share Card `ImageRenderer` passes a **fixed static timestamp** so exported PNGs render particles crisply.
- **Controls & Calendar:** User-selectable in Settings (`Auto by Month`, `Off`, `Snow`, `Fall Leaves`, `Rain`). `Auto by Month` maps Dec–Feb → `snow`, Mar–May → `rain`, Jun–Aug → `warmBreeze` (or subtle `none` if deferred to v1.1), Sep–Nov → `fallLeaves` — and users can manually pick any effect year-round.
- **Safety:** Respects `Reduce Motion` and `Low Power Mode` (auto-pauses animation) and stays subtle enough that readout contrast never drops below 4.5:1.

## 3. Locked v1.0 Theme, Typography & Material Lineup
- **Brand Typography:** **`Josefin Sans Bold` (`700`)** (`14.5pt`, `0.15–0.16em` tracking) exclusively for `GUT CHECK` wordmark and `GO WITH YOUR GUT.` Settings header. All UI, prompts, and porthole verdicts use **SF Pro** for instant arm's-length legibility.
- **v1.0 Backdrops (`WarmPaper` [Day] + `StarryNight` [Night]):**
  - **Day (`Warm Paper`):** Sunlit warm off-white paper backdrop (`#FFFFFF → #F6F5F1 → #EBE8DF`), **temperature-matched espresso-charcoal** `SHAKE OR TAP` button (`#27221D → #15120F` with warm champagne sheen), warm stone toggle (`#E6E2D8`), and warm parchment top-bar glass chips.
  - **Night (`Starry Night`):** Deep starry sky (`#172038 → #060913`) with twinkling stars (soft radial mask behind the `Ask anything...` / `Feeling Lucky` text band), moonlit outer rim on the ball, and frosted **Indigo Glass** controls (`Weighted Shimmer` primary button + subtle Indigo Glass `Classic | Feeling Lucky` toggle).
- **Fixed Prompt Slot:** Both `Classic` (`Ask anything...`) and `Feeling Lucky` share a fixed **`112pt`** vertical slot so toggling modes never shifts the sphere.
- **v1.0 Included Material Skins (5 Selectable in Settings):**
  1. `Obsidian Liquid` (Default — heavy billiard gloss + deep indigo fluid porthole)
  2. `Vintage Bakelite` (espresso resin + warm cream dial)
  3. `Honey Amber` (translucent tortoise resin + smoked glass)
  4. `Sea-Glass Jade` (deep emerald + mint fluid porthole)
  5. `Oxblood & Ivory` (deep burgundy lacquer + ivory ring)
- **v1.1 Unlockable Expansion Skins (`$4.99` Pro / 24h Rewarded Trial):** Additional Era / Retro skin packs (with live 1-roll preview before purchase/ad).

## 4. Hard Visual Guardrails
- **Hero Instrument Silhouette:** Every theme must read immediately as a **tactile physical toy/instrument** (distinct bezel, window/dial frame, recessed readout, and tactile trigger) — never a generic flat notes card.
- **Vertical Layout Budget (`40 / 35 / 25`):** Reserve ~40% for top identity + `promptZone`, ~35% for the hero `verdictZone` + progressive Best-of-3/5 pips (hidden on Roll #1), and ~25% for the thumb-zone dock so small screens never feel cramped.
- **No Mattel look:** Never use a black circle with a white circle containing an "8", or purple/indigo triangle-in-liquid knockoffs.
- **Readability & Dynamic Type:** Minimum **4.5:1** text contrast on the answer readout; long `Prompts` questions use adaptive `ScrollView` / `minimumScaleFactor(0.75)` so `Accessibility XXXL` text never clips inside fixed frames.
- **Safe-area & Thumb Reach:** Top header (`Brand` + `Settings`) clears the Dynamic Island cleanly; daily interactive controls (`Anytime | Prompts` switch, `Shake or Tap`, `Share`) stay reachable in the lower thumb zone.
