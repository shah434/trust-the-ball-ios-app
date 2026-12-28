# PRD 06 — Sharing & Share Card

- **Goal:** Deliver a **1-tap, ultra-clean, skin-matched share card** built for iMessage, Instagram Stories, and X — maximizing shareability with zero clutter and zero UI lag.

---

## 1. User Flow (1-Tap Native Share)
1. User rolls a verdict (or finishes a **Best of 3 / Best of 5** series).
2. Top-right **`↑ Share`** glass pill (`30pt` visual, `44×44pt` hit target) fades in on **Roll #1** (including after typing a custom `Ask anything...` question and hitting Return) and **once a Best-of-3 / Best-of-5 series finishes** — hidden/dimmed mid-series so unfinished cards are never shared accidentally.
3. **Series Finale Highlight:** When a Best-of-3 or Best-of-5 series finishes, the top-right **`↑ Share`** pill smoothly contracts (`0.62s`) into a glowing circular **`↑`** badge, **and** a one-tap **`SEND RULING ↑`** pill appears right below the porthole in thumb reach.
4. Tapping `Share` **immediately** opens the native iOS Share Sheet (`ShareLink` with a crisp `SharePreview` showing the verdict title + thumbnail) — no preview modal, no extra typing.
5. In `Feeling Lucky` mode, tapping `Share` records the highest engagement tier (`× 1.50`) in the preference engine.

---

## 2. Card Layout (Cleanliness & Context Rules)
- **Dimensions:** `1080 × 1350 px` (`4:5` portrait at `2x` scale) — fits iMessage bubbles, X previews, and Instagram Stories cleanly.
- **Visual Inheritance:** Uses `theme.shareBackground`, `theme.shareAccent`, `theme.shareText`, and the active `AmbientEffect` (`Snow`, `Fall Leaves`, `Rain`, `Warm Breeze`).
- **60%+ Negative Space & 3-Element Limit (Anchored `ZStack` Symmetry):**
  1. **Top Context (Upper Third, Quiet):**
     - In `Classic` (blank prompt): minimal mode label (`CLASSIC`) — 100% spoiler-free.
     - In `Classic` (custom `Ask anything...` typed): renders the user's exact typed question (never persisted to disk).
     - In `Feeling Lucky`: the short curated prompt question in muted type (`lineLimit(3)`, `minimumScaleFactor(0.8)`).
  2. **Centerpiece (Dead-Center `ZStack` Hero):** The **2–6 word verdict** in bold display type (`"CALL IT. GRAB FRIES."`), plus the **Series Strip** (`OFFICIAL RULING · ✓ ✗ ✓ · 2/3 YES`) *only* if Best of 3 or Best of 5 was completed — giving groups a fun souvenir for the group chat.
  3. **Footer (Single Brand Mark):** Printed **once** at bottom-center (`[App Name]`) — clean, no QR codes or loud watermarks.

---

## 3. Engineering & Privacy Guardrails
- **Deterministic Particle Snapshot:** Uses the pure `drawParticles(context:size:time:)` function with a **fixed static timestamp** — never a live `TimelineView` (prevents blank/broken particles in `ImageRenderer`).
- **Fast Async Export:** Implements `Transferable` (`Image` / `Data`) with cached backdrop textures so generating the PNG doesn't hitch the Share Sheet presentation.
- **Metadata-Free PNG:** Exported via clean PNG representation — zero EXIF, zero location, zero device/user identifiers.
- **Offline Ready:** Works 100% offline (Save Image, AirDrop, iMessage queue).
