# PRD 01 — Product & Scope (v1.0 Approval Skeleton)

- **Working Name:** `Gut Check` *(100% original; zero "Magic 8 Ball" or "8 Ball" references)*
- **Target Platform:** iOS 17+, iPhone portrait only
- **Target Cost:** `$0/mo` infra (`$99/yr` Apple Developer Program only)
- **Phase 1 Goal:** Clear Apple App Review (especially Guideline 4.3(b)) using **Manual Release** before building ads, IAPs, or extra skins.

---

## 1. Product Thesis
A **tactile, nostalgic, anytime prediction & gut-check toy** with a **separate Current Events mode**. Players shake or tap for instant, witty verdicts in `Anytime` mode, or test their intuition against real-world `Current Events` prompts — and export a clean, **spoiler-free share card** for friends.

## 2. Why This Passes Guideline 4.3(b) (Our Differentiator)
Apple restricts generic fortune-telling apps. This app is positioned and built as an **interactive decision & social gut-check toy**, not a passive astrology or fortune-telling oracle:
- **Dual-Mode Architecture:** Combines an `Anytime` zero-friction decision toy with a smart `Prompts` mode centered on **Social, Night Out, Food & Everyday Life** — plus light, fun **Pop-Culture / Seasonal Moments** (no dry macro-finance tonal whiplash).
- **On-Device Prompt Personalization:** `Prompts` mode quietly learns what you actually roll on vs. skip using bounded local weights (`0.3`–`2.0`), with zero login and zero data leaving the phone.
- **Best-of-3 / Best-of-5 Escalation:** Playful series mechanic — after roll #1 you can escalate to **Best of 3** (2/3 wins), and after roll #3 you can escalate to **Best of 5** (3/5 wins), with a dramatic tie-breaker beat.
- **1-Tap Spoiler-Free Share Card:** Tapping `Share` immediately opens the native iOS Share Sheet with a clean visual card (verdict + series pips + app name, zero typing).
- **Original Nostalgic Identity:** Distinct visual & sensory instrument (no black sphere, no white "8", no Mattel wording).

## 3. Core User Flows (v1.0)

### Mode A: `Classic` (Default — Zero Friction + Optional Inline Prompt)
1. User opens app → lands directly on the main instrument screen (zero onboarding walls, zero login, no topic weights).
2. Optional **inline `Ask anything...` whisper prompt** sits borderlessly in a fixed `112pt` slot above the ball (trailing caret pulses softly for 6s then fades out). Users can ignore it for an instant 1-tap roll, or tap to type up to 2 centered lines (`80` chars) and hit **Return** to roll immediately.
3. User **shakes** the phone or **taps** the primary button (`SHAKE OR TAP` weighted shimmer) or sphere.
4. Tactile transition plays (brief sensory animation + damped fluid physics + CoreHaptics — **haptics-only, zero audio**).
5. Screen reveals a crisp, witty verdict (tagged internally as `yes` / `no` / `maybe`), and **`↑ Share`** smoothly appears in the top-right (`44×44pt` hit target).
5. **No-Repeat Shuffle Bag:** Consecutive rolls never deal the exact same verdict twice in a row.
6. **Series Escalation (Best of 3 / Best of 5):**
   - After **Roll #1**: shaking/tapping `Shake or Tap` again starts a **fresh single roll**; tapping **"Disagree? Best of 3"** enters a Best-of-3 series (where shaking/tapping advances Roll 2 & 3).
   - During **Best of 3 / Best of 5** rolls: draws come from binary `yes`/`no` outcomes so the winner is always unambiguous.
   - **Tie-breaker tension:** When tied going into a deciding roll (`1–1` on Roll #3, or `2–2` on Roll #5), the roll stretches slightly longer (~0.85s) with a sharper final haptic detent.
   - **Sweep Delight:** Hitting a rare `3/3` or `5/5` unanimous sweep reveals a special micro-tag (e.g., `"5/5 SWEEP"`).
   - After **Roll #3**, user can finish or tap **"So close · Best of 5?"** (on a `2–1` near-miss) or **"Push to Best of 5"** to push it to 5 rolls.
   - After **Roll #5**: series locks with a final tally (e.g., `3/5 YES`) ready to **Share** or **New Roll**.
   - **Review Prompt:** Trigger Apple's native, zero-popup `requestReview()` *only* after a completed Best-of-3/5 series or `Share` on the user's 3rd+ session.
   - **State Persistence:** Active series progress survives brief app backgrounding via lightweight local state.
   - **One-Time `Feeling Lucky` Discovery:** After the user's 3rd `Classic` roll, show a tiny non-blocking inline hint (*"Out of ideas? Try Feeling Lucky"*), dismissed permanently once seen or tapped.

### Mode B: `Feeling Lucky` (Separate Mode — Hangout, Life & Cultural Moments)
1. User switches the single bottom toggle from `Classic` to `Feeling Lucky` (borderless floating question above the ball).
2. App displays a ready-made yes/no question picked by the **on-device preference engine**, with a quiet `NIGHT OUT ▾ · ↻` kicker (`13px` matched height) for optional 1-tap category filtering (`Auto`, `Night Out`, `Life & Food`, `Culture`) and tap-question-to-shuffle:
   - **Categories (Cohesive Vibe):** `Night Out / Date` (*"Go to the next spot?"*, *"Order dessert?"*), `Life / Food` (*"Order takeout?"*, *"Text them?"*), and `Culture / Moments` (fun, relatable timely yes/no prompts like *"New Year's resolution lasting past Feb?"*, *"Worth watching the sequel?"* — no percentages, no dry macro-finance).
   - **2-Bucket Multiplicative Preference Model (`[0.3, 2.0]`):** Separates **Weekday Daytime** (Mon–Fri 6am–6pm) from **Evenings & Weekends** so lunch habits don't distort Friday night prompts. Multiplicative updates (`× 1.25` roll, `× 1.50` Best-of-3/5, `× 0.96` quick-flip `<1s`, `× 0.85` deliberate skip `≥1s`) paired with global decay (`× 0.95`) prevent saturation.
   - **Guardrails:** **2-skip circuit breaker** (after 2 consecutive skips, forces a fresh category), max 2 consecutive from the same category, and **freshness scoring** (blocks last ~10 seen prompts, then gradually recovers older ones).
   - **Expired Fallback:** If any dated cultural prompts have passed, evergreen social/life prompts (`expiresAt: null`) keep the deck full.
3. User **shakes or taps** to ask, or taps **Next** to skip.
4. Screen reveals a **topic-aware witty verdict** (supporting the same **Best of 3 / Best of 5** escalation) and **1-tap Share / Copy**.
5. **Post-Series Flow (Increases Usage):** After a completed Best-of-3 / Best-of-5 in `Prompts`, the primary CTA advances cleanly to the **next fresh prompt** (no stuck reset on the same question).

### Voice & Tone Charter
- **Voice:** Dry, playful, slightly deadpan friend — never cheesy horoscope prose or generic AI filler.
- **Length:** Verdicts are **2–6 words max** so anyone across a dinner table can read them in half a second.
- **Polarity Clarity Rule:** Every verdict used in Best-of-3/5 must have unmistakable `YES` or `NO` polarity (either in the wording or via the visible pip indicator) so humor never confuses the scoreboard.

### 3-Second App Store Hook (Discovery Lens)
- Every core screen should immediately communicate three things in screenshots: **(1)** an original nostalgic tactile instrument (not a generic 8-ball), **(2)** `Prompts` + `Best of 3 / 5` for nights out & life decisions, and **(3)** seasonal atmosphere (`Snow`, `Leaves`, `Rain`).

### Supporting Flows (Minimal — Option C Settings Sheet)
- **Settings Sheet (`⚙` glass chip, `44×44pt` hit target):** Anchored with **`GO WITH YOUR GUT.`** (`Josefin Sans Bold`) + `×` close button and two clean underline tabs:
  - **`Look`:** Single inset card with **`Day Ball` / `Night Ball`** paired dot swatches (`Obsidian`, `Bakelite`, `Amber`, `Jade`, `Oxblood`, `Pearl` — Night default), **`Backdrop`** (`Auto / Day / Night`), and **`Atmosphere`** (`Snow / Leaves / Rain / Off`).
  - **`Feel`:** Single inset card with **`Shake to Roll`**, **`Haptics`**, and **`Your Mix · Reset Taste`**, plus a personalized offline footer (`<N> rulings · <% > Hard Yes · Mostly <Top Category>`).
- **Privacy Hygiene:** Zero storage of custom `Ask anything...` questions; local storage holds only anonymous category weights, toggles, paired Day/Night ball skins, `totalRulings`, and last-10 prompt IDs. Share Card PNGs export clean without extra metadata.

## 4. Explicit Non-Goals & v1.1 Promise
Do **not** build these until v1.0 is approved:
- No Google AdMob / ad SDKs / ATT prompt
- No StoreKit 2 paywall / `$4.99` Pro IAP
- No backend server, user accounts, login, or database
- No user-submitted questions (avoids Guideline 1.2 moderation requirements)
- No Home Screen widget, iPad layout, or Apple Watch app
- No real-money gambling, crypto, or third-party prediction market APIs (Kalshi/Polymarket)

**No Bait-and-Switch Promise:** Everything shipped in v1.0 (`Classic`, core `Feeling Lucky`, all 5 v1.0 material skins, Day/Night + default seasons) stays **free forever**. v1.1 monetization (`$4.99` Pro + Rewarded Ads) only adds net-new value (new Era/Retro skin packs, extra Season Effects, and bonus themed Prompt decks).

## 5. Success Criteria & Product Metrics
**Phase 1 (Engineering & Review Gate):**
- [ ] Approved on App Store Connect under **Manual Release** with zero 4.3(b) / 4.2 rejections.
- [ ] Cold launch to first shake/tap takes **< 1 second**.
- [ ] Zero network dependency, zero crashes, "Data Not Collected" privacy label.

**Phase 2 (Product & Engagement Signals, v1.1+):**
- [ ] **Activation:** Fast Roll #1 completion on first open.
- [ ] **Differentiator Adoption:** Meaningful % of sessions using **Best of 3 / 5** escalation or **`Prompts`** mode (if <5% after v1.1 launch, simplify or pivot before adding more packs).
- [ ] **Organic Virality:** Share button tap rate per 100 sessions.
