# PRD 07 — Security, Privacy & Legal Compliance

- **Goal:** Keep the app **zero-legal-headache**, App Store compliant (Guideline 4.3(b), 5.3.4, 3.2.2), and clean on privacy ("Data Not Collected" in v1.0).

---

## 1. Privacy Posture (v1.0 = "Data Not Collected")
- **Zero PII & Zero Network in v1.0:** No accounts, no login, no analytics SDKs, no ad SDKs, no location, no contacts, no microphone.
- **What `Anytime` Stores:** **Nothing.** There is no text input, and nothing about a user's private thoughts is ever recorded.
- **What `UserDefaults` Stores Locally:** Only 6 numeric category weights (`[0.3, 2.0]`), last-10 seen prompt IDs, and UI toggles (`sound`, `haptics`, `shakeToRoll`, `seasonEffect`).
- **Share Card PNGs:** Exported clean without EXIF, location, or device identifiers.
- **Clean Settings UX (Designer Rule):** Settings puts tactile toggles first (`Sound`, `Haptics`, `Shake to Roll`, `Season`), with a quiet muted footer (`Privacy & Info` → opens the **in-app offline Privacy Summary** + web Privacy Policy link on GitHub Pages, plus `"For entertainment purposes only."` calmly at the bottom).

---

## 2. Trademark, Copyright & IP Hygiene
- **Zero Mattel Overlap:** Original app name, icon, and instrument silhouette. Never use *"Magic 8 Ball"*, *"Magic Ball"*, *"8 Ball"*, or a black sphere with a white "8" circle anywhere in UI, copy, screenshots, or App Store keywords.
- **General Name Clearance:** Before locking the final name in App Store Connect, run a **USPTO + App Store search check** (Class 9 / Class 41) so we don't collide with another live trademark.
- **100% Original Copy:** All `Anytime` verdicts and `Prompts` are authored in-house — never copy-paste lines from other 8-ball apps or copyrighted media, and zero scraping/redistribution of Kalshi or Polymarket.

---

## 3. Gambling, App Store Category & Guideline 4.3(b)
- **Category & Age Rating:** Submit under **`Games` (Casual / Family or Trivia)** or **`Entertainment`** explicitly positioned as a *Social Party / Decision Game*; answer **`None`** on Simulated Gambling and Contests (`4+` / `9+` age rating).
- **Word Blacklist:** Never use *"bet"*, *"wager"*, *"odds payout"*, *"binary options"*, *"prediction market"*, or financial/medical/legal advice phrasing.
- **Pre-Drafted App Review Notes (for v1.0 Submission):**
  > *"This is an interactive social decision & hangout game—not a fortune-telling app. It features two modes (`Anytime` and `Prompts` with on-device topic adaptation across Night Out, Life, and Culture), a Best-of-3 / Best-of-5 escalation series, seasonal ambient effects, and 1-tap Share Cards."*
- **4.3(b) Contingency (Manual Release):** v1.0 submits under Manual Release with zero ads/IAP. If Apple requests differentiation, we lose only days and can strengthen the `Prompts` / series game loop without rewriting the app.

---

## 4. Security & v1.1 Readiness
- **Decode & Rendering Hardening:** Enforce strict bounds (`question ≤ 140 chars`, `verdict ≤ 40 chars`, max `500` prompts) and item-by-item safe decoding. Render all prompt/verdict strings strictly as **plain SwiftUI `Text`** (never HTML/`WKWebView` or unvalidated Markdown links) to prevent markup/link injection.
- **Strict HTTPS / ATS:** Keep iOS **App Transport Security** enabled — never set `NSAllowsArbitraryLoads = YES`. v1.1 remote `prompts.json` fetch must use HTTPS-only.
- **No Hardcoded Secrets:** Never bundle private API keys or signing secrets in the iOS binary.
- **v1.1 Monetization & Compliance Guardrails (Deferred):**
  - Verify `$4.99` Pro entitlements strictly via **StoreKit 2 `Transaction.currentEntitlements`** (Apple-signed on-device JWS — never trust a plain `UserDefaults` boolean).
  - Integrate **Google UMP Consent SDK (CMP)** for EEA/UK users alongside AdMob, **block gambling / sensitive ad categories**, sync `applicationMuted` with our Sound toggle, link Standard Apple EULA, update the App Store Privacy Label, and host `app-ads.txt`.
