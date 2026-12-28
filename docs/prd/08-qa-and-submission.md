# PRD 08 — QA & App Store Submission Plan (v1.0)

- **Goal:** Verify every edge case on real hardware and submit a clean, complete **v1.0 Approval Skeleton** to App Store Connect using **Manual Release** so we clear Guideline 4.3(b) before investing in Phase 2.

---

## 1. Real-Device QA Checklist (Must Pass Before Archiving)
- **Core Loop & Speed:**
  - Cold launch to first usable frame **< 1 second**.
  - Both `Anytime` and `Prompts` + `Best of 3` are reachable within **2 taps** (90-second reviewer clarity) with zero gesture collisions (`Anytime | Prompts` pill is tap-only).
  - After Roll #1, shaking/tapping `Shake or Tap` starts a fresh roll; `Best of 3` starts only via its pill; inside a series, shake/tap advances rolls cleanly.
  - Rapid double-taps / double-shakes during `rolling` are debounced cleanly (no double-counting Best-of-3/5).
  - Switching `Anytime ↔ Prompts` or tapping `Next` mid-roll cancels the pending roll `Task` cleanly.
  - Backgrounding and foregrounding keeps `CHHapticEngine` alive and preserves active Best-of-3/5 series state.
- **Prompts & Preference Engine:**
  - All `expiresAt` prompts past today's date are hidden; evergreen deck keeps `Prompts` populated.
  - 2-skip circuit breaker switches category after 2 consecutive skips; max 2 consecutive from same category.
- **Hardware, Haptics & Offline:**
  - App is 100% silent (zero audio) and never interrupts background music (Spotify/Apple Music).
  - Haptics fire cleanly and recover after backgrounding; Settings `Haptics` toggle disables them immediately.
  - Airplane Mode: `Anytime`, `Prompts`, 1-tap `Share` (Save Image), and Settings **offline Privacy Summary** all work cleanly with zero error popups.
- **Accessibility & Compatibility:**
  - Tested on smallest (iPhone SE), largest (Pro Max), and **iPad 2x Compatibility Mode** (ensures `ShareLink` popover and layout never clip — avoids Guideline 2.1 rejection).
  - `Accessibility XXXL` Dynamic Type verified; VoiceOver announces verdict automatically on reveal; `Reduce Motion` pauses particles and shortens roll to `0.2s`.
- **No Unfinished UI (Guideline 2.1 / 2.2):**
  - Zero `"Coming Soon"` labels, zero greyed-out Pro/Skin teasers, zero dead buttons.
- **Share Card:**
  - `Share` disabled mid-series; active on Roll #1 and completed Best-of-3/5.
  - Exported `1080×1350` PNG renders static particles cleanly with zero EXIF/metadata.

---

## 2. App Store Connect Submission Runbook
1. **Pre-Flight Checks:**
   - Final nostalgic skin is plugged in (no wireframe placeholder).
   - USPTO + App Store name check passed.
   - Live HTTPS **Privacy Policy URL** *and* **Support URL** (both on GitHub Pages, returning HTTP 200 with contact email).
2. **Metadata & Keyword Hygiene (Guidelines 4.3(b) & 2.3):**
   - Title, Subtitle, and Description position the app strictly as a **Social Decision, Night-Out & Hangout Game** — zero *"Fortune"*, *"Oracle"*, *"Psychic"*, or *"Predict the Future"* phrasing.
   - Zero trademarked/competitor terms (no *"Magic 8 Ball"*) in visible copy or hidden Keywords.
   - Screenshots match the **exact v1.0 binary** (no v1.1 skins or Pro badges mocked up).
3. **App Store Connect Settings:**
   - **Release Mode:** **`Manually release this version`** (critical — lets us keep v1.0 unpublished until we decide or add v1.1).
   - **Category:** `Games` (Casual / Family) or `Entertainment` framed as a social party/decision game.
   - **Age Rating:** `None` on Simulated Gambling / Contests (`4+` or `9+`).
   - **Privacy Label:** **`Data Not Collected`**.
4. **Screenshots & App Preview (Show Differentiators Fast):**
   - Optional **15s App Preview Video:** `Prompts → Shake → Best of 3 → Share Card` (proves interactivity and craft immediately).
   - **Screenshot 1:** Nostalgic instrument + `Anytime` verdict + seasonal atmosphere.
   - **Screenshot 2:** `Prompts` mode (`Night Out / Life` question + tailored verdict).
   - **Screenshot 3:** **Best of 3 / Best of 5** series pips + 1-tap Share Card.
5. **App Review Notes:** Paste pre-drafted differentiation summary from [PRD 07](07-security-privacy-and-legal.md).
