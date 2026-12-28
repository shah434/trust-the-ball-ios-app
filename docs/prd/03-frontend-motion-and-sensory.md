# PRD 03 — Frontend, Motion & Sensory

- **Goal:** Define the single-screen state machine, shake/tap input handling, Best-of-3/5 series UI, seasonal particle overlay behavior, and CoreHaptics + audio feedback.

---

## 1. Screen Architecture (1 Main Screen + 2 Sheets)
1. **Main Instrument View** (lands here immediately on launch):
   - **Top Bar:** App title/badge + Settings gear icon (clean, uncluttered).
   - **Context Area (`promptZone`):**
     - In `Anytime`: clean breathing room (plus subtle first-launch hint that fades forever after Roll #1).
     - In `Prompts`: question card with an **inline `Next →` / swipe-to-skip** control right on the card (keeps the bottom dock uncluttered).
   - **Center Readout Display (`verdictZone`):** Shows `idle` → `rolling` → `revealed` verdict. **Progressive disclosure:** Best-of-3/5 pips stay hidden on Roll #1 and appear only when the user escalates.
   - **Bottom Thumb-Zone Dock:** Primary `Shake or Tap` button + `Anytime | Prompts` segmented pill (tap-only so it never collides with `Prompts` card swipe) + `Share` / `Copy` + contextual series escalation pill (`Disagree? Best of 3` / `Still tied? Best of 5` / `Reset`).
   - **Ambient Overlay:** Non-interactive seasonal layer (`Snow`, `Fall Leaves`, `Rain`, or `Off`) spanning full screen behind/around controls.
2. **1-Tap Share Sheet:** Tapping `Share` immediately opens the native iOS `ShareLink` / Activity Sheet with the pre-rendered spoiler-free card (no extra preview editor).
3. **Settings Sheet:** Haptics toggle, Shake-to-Roll toggle, Season Effect (`Auto / Off / Snow / Fall Leaves / Rain`), "For entertainment only" note, offline Privacy Summary + web Privacy Policy link.

---

## 2. Interaction State Machine
```text
idle ──(shake or tap)──▶ rolling (0.55s–0.75s) ──▶ revealed
  ▲                                                    │
  └────────(Reset / Mode switch / Next Event)──────────┘
```
- **Input Debounce & Task Cancellation:** Ignore extra shakes/taps while `rolling` is active. Store the active roll in a cancellable `Task`; cancel immediately on `Reset`, mode switch (`Anytime ↔ Current Events`), or `Next Event` so stale reveals never overwrite new state.
- **Shake Detection (`CMMotionManager`):** Accelerometer magnitude threshold (`> 2.2G` + `0.8s` cooldown), **only active while `scenePhase == .active`, no modal sheet is presented, and `Shake-to-Roll` is enabled in Settings**. Tap button always works identically.

---

## 3. Motion & Seasonal Particles
- **Idle "Alive" State:** First open randomly displays **`ASK AWAY.`** or **`LET'S GO.`**; return opens display **`READY.`** with a slow pulsing blue-white halo directly around the letters (zero dot).
- **Damped Fluid Physics:** Every roll impulses the dark liquid mist inside the porthole (randomly alternating **Vortex Swirl**, **Harmonic Slosh**, or **Vortex + Slosh** — stronger on deciding/sweep rolls) with damped drag/spring physics until it coasts naturally to a stop.
- **Roll Transition (Randomized Signature Trio + 150ms Anticipation Hang):**
  - Keep the porthole dark/empty during the shake, decelerate, and snap the verdict in right as the ball settles.
  - Normal rolls randomly alternate (no immediate repeat) between **Pendulum Slosh**, **Deep Submerge & Rise**, and **Mechanical Detent**.
  - **3rd & 5th Rolls (Series Finale):** Always fire **Pendulum Slosh** (heavy side-to-side inertia wobble, `~0.85s` on `1–1` / `2–2` tie-breakers) paired with the Tie-Breaker Heartbeat haptic.
  - **Primary Button (`Weighted Shimmer` + `Hold-to-Charge`):** 6.5s calm diagonal sheen; pressing builds subtle charge glow; after 3+ rolls briefly flashes affirming streak (`ON A ROLL · X CALLS`) for 1.6s; on tied final rolls (`1–1` / `2–2`) flips calmly (`~3.1s`) between `DECIDING ROLL` and `SHAKE OR TAP`.
  - **Sweep Celebration (`3/3` or `5/5`):** Crisp **Ice-White / Silver-Cyan Aurora** flash on the ball + rising **silver/blue sparks** on the primary button (`0.45s` settle beat so users don't tap past it).
  - **Pip Pop-In:** Newly earned `✓` / `✗` tokens spring (`0.35 → 1.25 → 1.0`) into their dashed circles.
  - Under `Reduce Motion`, all transitions fall back to a clean `0.2s` cross-dissolve.
- **Seasonal Overlay (`Canvas` + `TimelineView`):**
  - `snow`: gentle drifting flakes with slight horizontal sway.
  - `fallLeaves`: warm autumn leaf silhouettes with slow rotation + drift.
  - `rain`: crisp angled streaks at low opacity.
  - **Shake Gust:** Physically shaking the phone briefly swirls/gusts the active particles before they settle calmly back down (auto-disabled under `Reduce Motion`).
  - **Gyroscope Light Glint:** Subtle 2–3px specular sheen on the instrument bezel/glass as the phone tilts (`CoreMotion`, active only in foreground and paused under `Reduce Motion`).
  - **Performance & Battery Rule:** Capped particle count (~25–45 particles), 60fps target, zero allocations per frame, and auto-paused when `Low Power Mode` or `Reduce Motion` is enabled.

---

## 4. Sensory Choreography (Haptics-Only, Zero Sound)
- **Zero Audio:** App produces **no sound effects** — completely silent and respectful at bars, dinners, or late at night.
- **Restraint & Beat Alignment:** Keep ambient particles subtle/quiet in the background while button compression and haptic detent **snap together on the reveal beat** (`revealed`).
- **CoreHaptics (`HapticEngineManager`):**
  - Tap / Shake start: light crisp tick; Rolling: 2–3 micro-pulses; **Tie-Breaker Heartbeat (`1–1` or `2–2`)**: two quick double-thump pulses right before the final detent; Reveal: firm detent.
  - **Lifecycle rule:** Wire `stoppedHandler` + `resetHandler` and auto-restart on `scenePhase == .active` (iOS stops `CHHapticEngine` on backgrounding). Fallback cleanly to `UIImpactFeedbackGenerator`.

---

## 5. Speed & Launch Performance Budget
- **Instant First Frame (< 1s Cold Launch):** Render the `idle` screen immediately; warm up `CHHapticEngine` and JSON prompt decoding asynchronously *after* the first frame appears (or lazy-init on first touch).
- **Async Share Card Export:** Generate `1080×1350` (`2x`) PNG via `Transferable` off the tap gesture with cached backdrop textures so tapping `Share` never hitches the main thread.
- **Debounced Persistence:** Keep preference weights in memory during rapid `Next` skips and flush to `UserDefaults` only after roll completion or app backgrounding.
