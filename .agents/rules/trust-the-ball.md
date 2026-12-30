---
trigger: always_on
description: Core product, visual, motion, accessibility, and engineering rules for Trust the Ball.
---

# Trust the Ball — Project Rules

## 1. Visual & Material Invariants
- **Full-Bleed Hero:** Keep the `316×316` sphere (`218×218` porthole) as the edge-to-edge centerpiece with no boxed containers around the stage.
- **70% Ball-Matched Ambient Light:** Every `BallSkin` casts a radial wash and gently breathing halo tinted by `SkinPalette.ambientColor` at `70%` intensity (gated on `!reduceMotion`), centered behind the sphere in Standard, Unfolded Duo (right half), and `BackScreenCompanionView`.
- **Layered Glass on Chrome Only:** Apply `.ultraThinMaterial` + specular rims to floating controls (`Share`, `Settings`, `"SHAKE OR TAP"`, mode toggle pill). **Never** wrap the top question (`promptSlot`) in a glass box or pill—keep it clean floating typography.
- **Locked Skin-to-Trim Pairings (Never Override or Randomize):**
  - `obsidian` (Prussian Slate) → Ice Blue (`#BAE6FD`)
  - `jade` (Jade) → Seafoam Mint (`#A7F3D0`)
  - `bakelite` (Bakelite) → Warm Bronze (`#E6C280`)
  - `oxblood` (Oxblood) → Rose Gold (`#F9C4B8`)
  - `pearl` (Pearl) → Platinum (`#CBD5E1`)
  - `amber` (Amber) → Warm Bronze (`#E6C280`)
  - `showAurora`, charge, and match-point states may only **brighten** `palette.trimColor`—never replace it with green, yellow, or hardcoded blue hues.
- **Brand Typography & Icons:** `BrandFont.wordmark` uses bundled `JosefinSans-Bold.ttf` (`UIAppFonts` in `Info.plist`). Light and Dark `AppIcon`s (`Oxblood + Gold` with `"YES"` centered) live in `Assets.xcassets/AppIcon.appiconset/`.

## 2. Tactile, Motion & Hardware Discipline
- **Heavy CTA Feel:** Keep `"SHAKE OR TAP"` damped and weighty (`0.955` scale, `3 pt` offset, `0.84` press haptic).
- **Roll Physics:** Normal rolls randomize across `pendulumSlosh`, `deepSubmerge`, and `mechanicalDetent` with a randomized `±60–100°` outer shell twist (never a `360°` whip); rolls #3 and #5 force `pendulumSlosh`.
- **3-Layer Tilt Parallax & Power:** Keep 30 Hz low-pass gravity parallax (`sheen`, `fluid`, `text`) disabled under `reduceMotion`, suppress shake when typing/settings/rolling/table-flat, and pause `ParticlesCanvasView` when inactive, in Low Power Mode, or idle `>15s`.

## 3. Interaction, Copy & Flow
- **Direct Verdicts:** Keep Classic-mode verdicts (`anytime_verdicts.json`) plain Yes/No/Maybe phrasing with no extra polarity badge above the verdict text.
- **Ask Anything Input:** Keep `"Ask anything..."` placeholder soft (`0.34`/`0.38` opacity), `60`-char limit, tap-anywhere-to-dismiss, no keyboard `"Done"` toolbar button, and Enter/Return acting strictly as **Done** (`isAskFocused = false` without inserting newlines or auto-rolling).
- **Persistent Share & Escalation Order:** Once `currentVerdict != nil`, keep the top-right `Share` pill visible with a uniform style across single and series modes. In `escalationRow`, check `rolls.count == 3 && seriesTarget == 3` (Best of 5) **before** `doneSeries` (`"SEND OUTCOME ↑"`).
- **Zero-Collection Privacy:** Keep all prompts, verdicts, taste weights, and stats 100% on-device with zero network calls or tracking.

## 4. Engineering, Accessibility & Execution Guardrails
- **Modern SwiftUI & HIG:** Use `@Observable`, enum-typed `@AppStorage`, `Task.sleep(for:)`, `.task`, `foregroundStyle()`, `clipShape(.rect(...))`, Dynamic Type scaling, `11 pt` minimum font size, VoiceOver labels/traits, `44 pt` Settings touch targets, scrollable `.medium`/`.large` Settings sheet, and confirmation before `"Reset Taste"`.
- **Audit Override Branches:** Whenever changing a visual property, read the entire computed property and all modifier branches (`showAurora`, `polarityPulse`, `doneSeries`, etc.) so earlier `if` blocks cannot mask the change.
- **Cancel Overlapping Delayed Tasks:** Store every delayed UI-state `Task` (`rollTask`, `auroraTask`, `backSleepTask`, `idleWatchTask`, `chargeTask`, `polarityTask`) in its own property and `.cancel()` it before starting a new one or resetting state—never let an earlier roll's cleanup timer turn off a newer roll's state.
- **Keep Outer Glows Outside `.drawingGroup()`:** Never apply `.drawingGroup()` over views with outer `.shadow(...)` or aurora strokes, since `.drawingGroup()` clips tightly to the view's bounds.
- **Ship Assets, Not Just Mocks:** When the user approves a color, font, or icon from an HTML mock, immediately update the actual `.xcassets`, `Info.plist`, and `project.pbxproj` files.
- **Verify Before Finishing:** Re-check every user constraint against the edited Swift files and run `xcodebuild` (noting Duo/Pocket Cover parity) before reporting completion.
