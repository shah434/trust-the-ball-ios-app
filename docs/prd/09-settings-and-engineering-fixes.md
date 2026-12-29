# 09 — Settings Sheet & v1.0 Engineering Fixes

**Status:** Locked (Phase 1 — Build Ready)  
**Scope:** Complete specification for the `⚙` Settings sheet and the 5 real-device hardening fixes audited from our User, iOS Engineer, Game-Feel, and App Store Reviewer personas.

---

## 1. Settings Sheet Specification (`⚙`)

### Entry & Presentation
- **Trigger:** Top-right `30pt` circular glass chip (invisible `44×44pt` hit target via `contentShape`).
- **Presentation:** Native SwiftUI `.sheet` with `.presentationDetents([.medium])`, `.presentationDragIndicator(.visible)`, subtle glass styling matched to **Warm Paper** / **Starry Night**.
- **Guardrail:** Opening Settings automatically pauses **CoreMotion** shake detection so bumping the phone while adjusting toggles never triggers a roll behind the sheet.

### Sections & `@AppStorage` Keys

| Section | Control | Options / Default | `@AppStorage` Key | Behavior |
|---|---|---|---|---|
| **Header** | `GO WITH YOUR GUT.` + `×` close | Left-aligned in **`Josefin Sans Bold`** (`14.5pt`, `0.15em` tracking); no subline | — | Clean, calm anchor echoing `GUT CHECK`. |
| **Tab: `Look`** | Single inset card (`Ball Design` / `Backdrop` / `Atmosphere`) | **`Day Ball`** / **`Night Ball`** paired dots (`Obsidian`, `Bakelite`, `Amber`, `Jade`, `Oxblood`, `Pearl`); **`Backdrop`** (`Auto / Day / Night`); **`Atmosphere`** (`Snow / Leaves / Rain / Off`) | `dayBallSkin`, `nightBallSkin`, `themeMode`, `seasonLayer` | Context-aware label swaps automatically between `Day Ball` and `Night Ball` so each theme remembers its own sphere (`Obsidian` Day default, `Pearl` Night default). |
| **Tab: `Feel`** | Single inset card (`Shake to Roll` / `Haptics` / `Your Mix`) | `Shake` (`true`), `Haptics` (`true`), **`Reset Taste`** action | `shakeEnabled`, `hapticsEnabled`, `promptWeights` | Pauses CoreMotion automatically while Settings sheet is open. |
| **Reduce Motion** | System-synced (no duplicate row) | Mirrors `UIAccessibility.isReduceMotionEnabled` | — | Automatically replaces fluid slosh & particles with crisp `0.2s` crossfades. |
| **Footer** | Personalized Local Stat (`Feel` tab) | `"<N> rulings · <% > Hard Yes · Mostly <Category>"` | `totalRulings`, `yesCount` | 100% on-device (`$0` backend, `Data Not Collected`). |

### Intentionally Excluded from v1.0 Settings
- No login / account creation.
- No ad consent / restore purchases rows (deferred to v1.1 monetization).
- No audio toggle (app is strictly **haptics-only**).
- No notification permission toggle (deferred until notification UX is designed properly).

---

## 2. The 5 v1.0 Engineering Hardening Fixes

### Fix 1 — No-Repeat Fisher-Yates Shuffle Bag
- Maintain an in-memory shuffled queue per deck (`anytimeVerdicts`, `prompts`).
- Pop one item per roll; when exhausted, reshuffle using Fisher-Yates.
- If the new head equals `lastVerdictText`, swap it with a random index `1..<count`.
- Guarantees zero back-to-back repeats and eliminates "feels rigged" streaks.

### Fix 2 — Dual-Axis Shake + Cooldown (`CoreMotion`)
- Poll accelerometer at **`30Hz`** (not `100Hz`) to minimize power draw.
- Require acceleration magnitude **> `1.35g`** across **at least 2 axes** OR a **2-sample vector pulse > `1.55g`** within `220ms` (`750ms` cooldown) so casual wrist shakes trigger effortlessly without false table triggers.
- Enforce an **`800ms` cooldown** after each roll.
- Ignore shakes whenever:
  - `isAskFocused == true` (keyboard open)
  - `isSettingsOpen == true`
  - `isRolling == true`
  - `shakeEnabled == false`

### Fix 3 — Keyboard-Aware Sphere Lift (`@FocusState`)
- Track `@FocusState private var isAskFocused: Bool` on the borderless `Ask anything...` vertical `TextField` (max 2 centered lines, `80` chars, `.submitLabel(.go)`).
- While focused:
  - Scale sphere smoothly to `0.78` with slight upward lift so it stays clear on **iPhone SE / Mini / 15**.
  - Dim bottom dock gently (`0.45`).
- Pressing **Return** or tapping the sphere dismisses the keyboard and rolls immediately.

### Fix 4 — Battery-Safe Particles & Glass (`120Hz ProMotion`)
- Run seasonal `Canvas(rendersAsynchronously: true)` particle updates at **`60fps`** (`.animation(minimumInterval: 1.0 / 60.0)`) and `StarsBackdropView` with math-based clear zone + `.drawingGroup()`.
- Automatically pause rendering when:
  - `scenePhase != .active`
  - `ProcessInfo.processInfo.isLowPowerModeEnabled == true`
  - `reduceMotion == true`
  - No user interaction for **`15s`** (wakes instantly on tap, roll, or mode switch).
- Use layered semi-opaque gradients instead of live `ultraThinMaterial` blurs on stationary controls (`SHAKE OR TAP` pill, top-bar chips).

### Fix 5 — Contrast, Safe Area & App Store Review Safety
- **`Ask anything...` contrast:** `50%` opacity in both **Starry Night** (`rgba(226,232,240,0.50)`) and **Warm Paper** (`rgba(39,34,29,0.50)`) so it stays readable under bar glare and sunlight.
- **Home Indicator clearance:** Bottom padding `max(geo.safeAreaInsets.bottom, 12)` under `Classic | Feeling Lucky`.
- **Guideline 4.3(b) & Legal copy:** Zero `"8 Ball"`, `"Magic"`, `"casino"`, `"bet"`, `"odds"`, or `"jackpot"` strings anywhere in UI, bundle ID, or App Store metadata.
