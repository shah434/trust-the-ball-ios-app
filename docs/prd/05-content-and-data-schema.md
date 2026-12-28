# PRD 05 — Content, Data Schema & Preference Engine

- **Goal:** Define the exact local JSON schemas, starter deck sizes, editorial/security guardrails, expired-event fallback, and the on-device 2-bucket preference engine math.
- **v1.0 Infra:** 100% bundled local JSON (`$0/mo`, zero network), structured with `schemaVersion` so v1.1 static HTTPS CDN updates drop in cleanly.

---

## 1. Data Model 1 — `AnytimeVerdict` (`anytime_verdicts.json`)
Starter size: **24–30** verdicts (balanced across `yes`, `no`, `maybe`).

```json
{
  "schemaVersion": 1,
  "verdicts": [
    { "id": "any_01", "text": "HARD YES.", "polarity": "yes" },
    { "id": "any_02", "text": "SKIP IT.", "polarity": "no" },
    { "id": "any_03", "text": "SLEEP ON IT.", "polarity": "maybe" }
  ]
}
```
- **Shuffle-Bag Rule:** Never deal the same `id` twice in a row.
- **Locked Best-of-3 / 5 Rule:** Roll #1 draws from `yes`, `no`, or `maybe`. Once escalated to **Best of 3** or **Best of 5**, rolls draw strictly from `yes` and `no` so every series has an unambiguous winner.

---

## 2. Data Model 2 — `PromptDeck` (`prompts.json`)
Starter size: **75–90** prompts (**~25–30 per category**), each carrying **4–6 topic-aware verdicts** (`yes` & `no`).

```json
{
  "schemaVersion": 1,
  "prompts": [
    {
      "id": "no_01",
      "question": "Should we go to the next spot?",
      "category": "nightOut",
      "expiresAt": null,
      "verdicts": [
        { "id": "no_01_y1", "text": "ONE MORE SPOT.", "polarity": "yes" },
        { "id": "no_01_y2", "text": "GO. DON'T OVERTHINK.", "polarity": "yes" },
        { "id": "no_01_n1", "text": "CALL IT. GRAB FRIES.", "polarity": "no" },
        { "id": "no_01_n2", "text": "BED IS CALLING.", "polarity": "no" }
      ]
    }
  ]
}
```
- **Categories:** `nightOut` (`Night Out / Date`), `lifeFood` (`Life / Food`), `cultureMoments` (`Culture / Moments`).
- **Holiday / Date-Aware Boost (`activeOn`):** Optional `"MM-DD"` (or `"friday13"`) field on special seasonal prompts (e.g., NYE, Valentine's Day, Halloween) so they float to the top of `Prompts` on that date.
- **Simple Date Format:** `expiresAt` uses `"YYYY-MM-DD"` (or `null` for evergreen) with a dedicated parser — avoids Swift ISO-8601 fractional-second traps.
- **Expiration & Evergreen Fallback:** Filter out items where `expiresAt < today`. Keep **≥ 60** evergreen prompts (`expiresAt: null`) so `Prompts` is never empty.
- **Security & Decode Hardening:** Decode asynchronously once and cache in memory. Validate item-by-item: enforce `question ≤ 140 chars`, `verdict ≤ 40 chars`, `max 500 prompts`, and require at least one `yes` and one `no` verdict per prompt (drop malformed items safely). v1.1 remote updates must use **HTTPS-only**.

---

## 3. On-Device Preference Engine (`Prompts` Mode Only)
Stored in memory during rapid browsing and flushed to `UserDefaults` on roll completion or backgrounding (`0` PII, `0` `Anytime` data).

- **2-Bucket Matrix (`[0.3, 2.0]`, starts at `1.0`):**
  - `weekdayDaytime`: Mon–Fri `06:00–17:59`
  - `eveningWeekend`: `18:00–05:59` + Sat/Sun
- **Single Highest-Tier Update + Mean Re-Normalization:**
  - Never stack multiple multipliers on the same prompt. Apply **only the highest engagement tier** reached on that prompt:
    - Quick flip (`Next` `< 1.0s`): `× 0.96`
    - Deliberate skip (`Next` `≥ 1.0s`): `× 0.85`
    - Single roll: `× 1.20`
    - Escalated Best of 3 / 5: `× 1.35`
    - Shared card: `× 1.50`
  - **Mean Re-Normalization:** After updating the active category, scale all 3 weights in the active bucket so their **mean stays `1.0`**, then clamp to `[0.3, 2.0]`. Categories compete relatively and never drift together to the floor or ceiling.
- **Selection Guardrails:**
  - **2-Skip Circuit Breaker:** After 2 consecutive skips, force the next prompt from a different, under-represented category.
  - **Variety Cap:** Max 2 consecutive prompts from the same category.
  - **Freshness:** Block the last `10` shown prompt IDs; older seen prompts regain eligibility smoothly once unseen ones run low.

---

## 4. Editorial & Legal Guardrails (Content Ops)
- **Voice & Length:** Deadpan, playful friend; verdicts **2–6 words max** with unmistakable `YES` or `NO` polarity.
- **Strict Blacklist:** No Mattel trademarks (*"Magic 8 Ball"*, *"8 Ball"*), no gambling/betting terms (*"wager"*, *"bet"*, *"payout"*), no medical/legal advice, no defamation of real people, and no unsafe drinking/driving dares.
