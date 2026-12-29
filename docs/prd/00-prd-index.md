# PRD Roadmap & Index

Lean, solo-developer PRD suite designed to **de-risk Apple App Review (Guideline 4.3(b)) first** before investing in ads, IAPs, extra skins, or remote infrastructure.

## Personas in the Room
Full persona research, habits, and pain points: **[00-persona-research.md](00-persona-research.md)**

1. **The Solo Gut-Checker** — Impulse opens (lunch, late-night); wants <1s launch-to-roll and Best-of-3 when they disagree.
2. **The Social Referee** — Pulls the phone out on dates / nights out as a physical prop; wants big readability, haptics, and `Night Out` prompts.
3. **The 2-Second Scroller** — Sees a 1-tap Share Card in iMessage/X and decides whether to tap.
4. **The Apple App Reviewer** — Evaluates in ~90s for Guideline 4.3(b), 4.2, 2.1, and privacy/trademark compliance.
5. **The Accessibility User** — Relies on VoiceOver, Dynamic Type, high contrast, or Reduce Motion (needs tap fallback for shake).
6. **Future You (Content Operator)** — Needs updating `Current Events` once a month to take ~10 minutes.
7. **The Legal/Security Skeptic** — Guards against trademark creep, gambling/financial phrasing, unsafe remote JSON, ad category age-rating drift, and SDK data leaks.

---

## Phase 1 — Write Before Building v1.0 ("Approval Skeleton")
Goal: Ship a tiny, complete, genuinely differentiated v1.0 to App Store Connect (**Manual Release**) to clear Apple Review before spending time on monetization.

| # | Document | Status | Scope |
|---|---|---|---|
| **01** | [01-product-and-scope.md](01-product-and-scope.md) | Locked | Pitch, `Anytime` + `Current Events` modes, Best-of-3 / Best-of-5 escalation, non-goals, 4.3(b) differentiation |
| **02** | [02-design-system-and-tokens.md](02-design-system-and-tokens.md) | Locked | Theme token contract + skin-independent seasonal overlay (`snow`, `fallLeaves`, `rain`) |
| **03** | [03-frontend-motion-and-sensory.md](03-frontend-motion-and-sensory.md) | Drafted | Screen states, shake/tap debounce, Best-of-3/5 flow, CoreHaptics, mute-respecting audio |
| **04** | [04-accessibility-and-motion.md](04-accessibility-and-motion.md) | Locked | VoiceOver, Dynamic Type, Reduce Motion, color-blind safe pips, Shake toggle |
| **05** | [05-content-and-data-schema.md](05-content-and-data-schema.md) | Locked | Local JSON schemas, 75–90 prompts, 2-bucket preference math, security & editorial rules |
| **06** | [06-sharing-and-share-card.md](06-sharing-and-share-card.md) | Locked | 1-tap share card (`1080×1350`), `Prompts` context vs `Anytime` spoiler-free, `ZStack` symmetry |
| **07** | [07-security-privacy-and-legal.md](07-security-privacy-and-legal.md) | Locked | Zero-PII posture, USPTO/Mattel/gambling blacklist, StoreKit 2 & UMP readiness |
| **08** | [08-qa-and-submission.md](08-qa-and-submission.md) | Locked | Real-device + iPad compatibility QA, Manual Release runbook, metadata/4.3(b) safeguards |
| **09** | [09-settings-and-engineering-fixes.md](09-settings-and-engineering-fixes.md) | Locked | Complete `⚙` Settings sheet (`@AppStorage`) + 5 persona-audited engineering fixes (shuffle bag, `1.35g` shake guard, keyboard lift, 60fps async particles, contrast/4.3(b)) |
| **10** | [10-v1-polish-and-magical-moments.md](10-v1-polish-and-magical-moments.md) | Locked | `1.0 (2)` Pearl Dark icon & Night Mode default, 3D rounded sphere shading, seamless ground shadow, ball-matched `TactileGlassButtonStyle` CTA, `AvenirNext` typography, 60fps pipeline, 5 magical moments, `1.35g` shake, `ITSAppUsesNonExemptEncryption = false` |

## Phase 2 — Write *After* v1.0 Clears App Review (v1.1)
| # | Document | Status | Scope |
|---|---|---|---|
| **10** | `10-monetization-and-ads.md` | Deferred | StoreKit 2 (`$4.99` Pro) + Blended AdMob Rewarded Video (24h skin/pack trials + **trial-expiry conversion prompt**, zero ads on `Anytime`/core `Prompts`, `applicationMuted` sync, offline fallback, ATT, category blocking, `app-ads.txt`) |
| **11** | `11-remote-content-cdn.md` | Deferred | Static `prompts.json` on GitHub Pages/CDN, versioned cache, strict parsing, offline fallback |
| **12** | `12-aso-and-growth.md` | Deferred | App icon, subtitle, screenshots, keywords, Era theme unlocks, Home Screen widget, **interactive prompt deep-links** (new user acquisition) |
