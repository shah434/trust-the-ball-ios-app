# PRD 04 — Accessibility & Motion

- **Goal:** Ensure every core loop (`Anytime`, `Prompts`, `Best of 3 / 5`, `Share`, `Seasons`) is effortless for VoiceOver, Dynamic Type, Reduce Motion, and color-blind users — while also satisfying Apple App Review accessibility expectations.

---

## 1. Input Alternatives (Motor & Shake)
- **Shake Never Required (and Optional to Disable):** Every shake action has an equal, prominent **`Shake or Tap`** button with a minimum **`44×44 pt`** hit target (including `Next`, `Share`, `Best of 3/5`, and `Settings`). Users can also **turn off Shake-to-Roll** in Settings to prevent accidental triggers from tremors or walking.
- **One-Handed Reach:** Primary roll, `Next`, `Best of 3/5`, and `Share` controls sit in the lower thumb zone (supporting swipe/tap ease on large screens like Pro Max).

---

## 2. VoiceOver & Screen Reader Flow
- **Meaningful Labels & Hints:**
  - Mode toggle: `"Mode, Anytime"` / `"Mode, Prompts"`.
  - Primary button: `"Roll for an answer"` (hint: `"Or shake your phone"`).
  - Best-of-3/5 pips: announce **numeric summary** (`"Series 2 of 3: 1 Yes, 1 No"`), never raw decorative symbols.
- **Auto-Announcement on Reveal:** Post `AccessibilityNotification.Announcement` when `rolling → revealed` completes so VoiceOver reads the verdict immediately without needing to swipe around.
- **Hidden Decorative Layers:** Seasonal particles (`Snow`, `Fall Leaves`, `Rain`) and skin textures use `.accessibilityHidden(true)`.

---

## 3. Dynamic Type & Contrast
- **Adaptive Prompt & Verdict Zones:** Long `Prompts` questions and verdicts support `Dynamic Type` up to `Accessibility XXXL` without clipping (using `minimumScaleFactor(0.75)` + `ScrollView` fallback when text exceeds container height).
- **Color-Blind Safe Series Pips:** Best-of-3 / Best-of-5 pips never rely on red/green color alone — pair distinct **shapes/symbols** (`✓` vs `✗` vs `•`) with high-contrast fills.
- **Contrast Floor:** Text over any texture or seasonal particle layer maintains **≥ 4.5:1** contrast; respects **`Reduce Transparency`** and **`Increase Contrast`** system settings.

---

## 4. Motion & Visual Comfort (`Reduce Motion`)
- **When `accessibilityReduceMotion` is ON:**
  - Seasonal particles (`Snow`, `Fall Leaves`, `Rain`) pause/hide cleanly.
  - Roll transition swaps spring bounce/text scramble for a crisp, fast **cross-dissolve (`0.2s`)** — including on tie-breakers so the button never feels frozen. Zero flicker or strobe effects.
- **Audio & Haptic Independence:** Visual reveal never depends solely on sound or haptics.
