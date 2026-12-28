# Persona Research, User Habits & Pain Points

Research synthesis on how and why consumers actually use decision-maker, coin-flip, and 8-ball-style apps — and how we design around their real habits.

---

## 1. When People Actually Open the App
Unlike daily morning rituals (like Wordle), decision apps are **impulse and transition-moment** apps. Usage spikes during:
- **Food & Routine Paralysis:** Lunch/dinner (*"Order takeout or cook?"*, *"Coffee #2?"*).
- **Friday Nights, Dates & Hangouts:** Bars, restaurants, group hangs (*"Go to the next spot?"*, *"Order dessert?"*, *"Who picks the movie?"*).
- **Late-Night Scrolling:** Indecision & overthinking (*"Should I text them?"*, *"Buy this or sleep on it?"*).
- **Procrastination / Chores:** Breaking inertia (*"Gym now or tomorrow?"*).

---

## 2. Core Behavioral Psychology
1. **The "Gut Check" (Revealed Preferences):** People rarely obey the screen blindly — they use it as an emotional mirror. Getting a `NO` and feeling disappointed immediately reveals what they actually wanted, triggering the classic **"Best 2 out of 3!"** urge.
2. **Choice Overload & Decision Fatigue:** Outsourcing low-stakes calls saves mental energy.
3. **Outsourcing Blame / Eliminating Regret:** If a random choice flops, it's funny instead of stressful (*"The app told us to go!"*).

---

## 3. Core User Personas & Pain Points

### Persona A: The Solo Gut-Checker
- **Who:** 18–38 mobile user at lunch, at their desk, or scrolling in bed late at night.
- **Habits:** Opens on impulse for 15–45 seconds; wants zero thinking and an immediate answer.
- **Pain Points:**
  - Any onboarding screen, login wall, or pre-roll video ad causes instant abandonment.
  - Generic repetitive answers (*"Ask again later"*) feel stale fast.
- **How We Solve It:** Opens straight into `Anytime` mode (<1s launch-to-roll), no-repeat shuffle bag, and **Best-of-3 / Best-of-5** escalation when they disagree with Roll #1.

### Persona B: The Social Referee (Date / Night Out / Friends)
- **Who:** Someone sitting at a bar, dinner table, or living room with 1–4 other people.
- **Habits:** Holds the phone up as a physical prop/tie-breaker so everyone can see and react together.
- **Pain Points:**
  - Tiny text or cluttered UI is awkward to read across a table.
  - Silent, flat taps feel lifeless in a noisy room; loud surprise ad videos are embarrassing.
  - Blank-mind moments when nobody knows what to ask next.
- **How We Solve It:** Big, high-contrast centerpiece verdict, crisp CoreHaptics + mute-respecting tactile clicks, **`Prompts` mode** loaded with `Night Out / Date` questions, and **1-tap Share Card** for the group chat.

### Persona C: The 2-Second Scroller (Discovery / Acquisition)
- **Who:** Sees a friend's screenshot in iMessage, Instagram Stories, or X.
- **Habits:** Decides in 2 seconds whether the aesthetic/joke is cool enough to ask *"What app is that?"*.
- **Pain Points:** Ugly watermarked ads or generic black 8-ball graphics get ignored.
- **How We Solve It:** Distinct nostalgic skin + seasonal particles (`Snow`, `Fall Leaves`, `Rain`) baked cleanly into every 1-tap Share Card.

---

## 4. Supporting / Gatekeeper Personas

| Persona | What They Care About | Key Pain Point / Risk | Our Guardrail |
|---|---|---|---|
| **Apple App Reviewer** | Guidelines 4.3(b), 4.2, 2.1, Privacy | Rejects generic fortune-tellers, empty expired tabs, or broken buttons | Dual mode (`Anytime` + `Prompts`), Best-of-3/5, evergreen fallback, v1.0 zero-ad skeleton |
| **Accessibility User** | VoiceOver, Dynamic Type, Reduce Motion | Shake-only apps and fixed retro boxes clip text or block input | Tap button always mirrors shake; adaptive text scaling; Reduce Motion pauses particles |
| **Future You (Content Op)** | Monthly `Current Events` updates | Writing & deploying new prompts shouldn't take hours | Simple JSON schema with `expiresAt` + evergreen fallback (and CDN fetch in v1.1) |
| **Legal / Security Skeptic** | Zero lawsuits, zero App Store bans | Mattel trademarks, Kalshi/Polymarket ToS, 17+ gambling drift | Original name/skin, in-house questions only, "entertainment only" note, no gambling ads |

---

## 5. The Retention Trap & Our Counter-Strategy
- **The Trap ("Utility Truncation"):** Once a user settles their 1 dilemma, they close the app and may not reopen it for weeks.
- **Our Counters:**
  1. **Prompts Mode + Bounded Weights (`0.3`–`2.0`):** Gives users something fun to roll on even when their mind is blank, quietly adapting to what they roll on vs. skip.
  2. **Physical Toy Feel + Seasons:** Nostalgic skins + `Snow / Fall Leaves / Rain` make it fun to pull out around friends.
  3. **v1.1 Home Screen Widget:** Surfaces a 1-tap prompt right on their Home Screen during natural decision windows without spammy notifications.
