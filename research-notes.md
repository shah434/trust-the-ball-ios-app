# 8-ball app: research notes

Researched December 17, 2026. Covers a Magic 8 Ball-style iOS app, not pool.

## Where things stand

- A generic 8-ball app looks like a weak business: crowded market, low likely income, and Apple restricts new fortune-telling apps.
- Recommended angle (not yet decided): **friend-made balls**. You write the answers in a friend's voice and send them the ball.
- Kalshi tie-in: an optional extra at most, and only with Kalshi's written permission.
- Nothing has been built, and Kalshi has not been contacted.

## Market

US App Store listings, checked December 17, 2026:

| App | Released | Ratings | In-app purchases |
|---|---|---|---|
| [Magic 8 bit 8 ball](https://apps.apple.com/us/app/id1071800677) | 2016 | 15,035 | $2.99 to remove ads |
| [Magic 8 Ball: Yes or No Oracle](https://apps.apple.com/us/app/id1350275788) | 2018 | 1,505 | $0.99–$31.99, including subscriptions |
| [Magic 8 Ball - Ask & Shake](https://apps.apple.com/us/app/id1585504007) | 2021 | 1,228 | $2.99 premium |
| [AI8: AI Magic 8 Ball](https://apps.apple.com/us/app/id6739271000) | 2025 | 34 | Paid AI answers; price not checked |

- A "magic 8 ball" search showed eight apps launched since January 2025. Seven have five or fewer ratings.
- AppGoblin estimates the leader has [857K installs but 3.3K monthly users](https://appgoblin.info/apps/1071800677).
- The creator-branded [Balls of Fortune](https://apps.apple.com/us/app/id1571755222) has 2,487 ratings at 4.9 stars, a hint that personality may matter more than the ball.

## Money

- **8-ball apps:** AppGoblin only gives "under $10K a month" for the leaders. No precise figure found.
- **Subscription apps, one year after launch** ([RevenueCat 2026](https://www.revenuecat.com/state-of-subscription-apps-2026/)): median about $72 a month, top quarter from $429, top 10% from about $2,574.
- **Ad estimate (my calculation):** 3,300 monthly users x 8 full-screen ads x about $10 per 1,000 views = about $265 a month. Published ad rates vary widely ([one source](https://blog.playio.co/rewarded-ad-benchmarks-2026)).
- **Resale:** ad-supported and utility apps sell for about [1.8–3.5x yearly profit](https://www.feinternational.com/blog/how-to-sell-a-mobile-app). At $250 a month profit, that is roughly $5,400–$10,500. Tiny apps may get less.
- **Bundles:** value comes from each app earning money, not from the number of apps.

## Costs

From general knowledge, not checked:

- Apple developer membership: $99 a year
- Hosting: $0–$20 a month at small scale
- Apple's cut: 15% of sales in its small business program
- Legal advice for a Kalshi version: no quote

## App Store and trademark risks

- [Guideline 4.3(b)](https://developer.apple.com/app-store/review/guidelines/): fortune telling is named as a category where new apps must be meaningfully different or improved.
- Guideline 4.3(a): no multiple versions of the same app, so reskins for a bundle are risky.
- "Magic 8 Ball" is a [live registered trademark](https://tsdr.uspto.gov/statusview/sn72134921). Mattel [successfully opposed "Magic Ball"](https://www.jonesday.com/de/practices/experience/2009/09/mattel-succeeds-in-trademark-opposition-against-alawar-entertainments-magic-ball). Use an original name and look.

## Recommended concept: friend-made balls

- Write 20 answers in someone's voice, then send the ball as a gift.
- Growth: every ball made gets sent to someone.
- Reasons to return: Home Screen widget, iMessage version, group balls.
- Pricing idea: first ball free, then $2.99–$4.99 once for unlimited balls and themes.
- Test: give a prototype to 20 people. Continue if at least 8 send a ball unprompted and some recipients make their own. These cutoffs are a judgment call, not a benchmark.

## Kalshi tie-in

**Idea:** answer real questions with live odds, such as "Will the Fed cut rates?" → "Outlook good: 72%" (made-up example).

**Blocker:** [Kalshi's developer agreement, v1.1](https://kalshi-public-docs.s3.amazonaws.com/Kalshi-Developer-Agreement.pdf):

- Section 3: API use is limited to a member's own trading.
- Section 3.1: no sharing its data with third parties without prior written authorization.
- Section 3.2: no facilitating trading or account creation by other members.
- Section 6.4: public statements and marketing about Kalshi need prior written approval.
- Section 8: Kalshi can end access at any time, for any reason.

**Other risks**

- Apple requires licences and location limits for real-money gaming, and bans apps that facilitate binary options trading ([guidelines 5.3.4 and 3.2.2](https://developer.apple.com/app-store/review/guidelines/)).
- Sports contracts are blocked in [Massachusetts](https://www.yogonet.com/international/news/2026/12/15/127765-massachusetts-high-court-unanimously-upholds-injunction-blocking-kalshi-sports-contracts) (upheld December 14, 2026) and [Michigan](https://covers.com/industry/michigan-kalshi-reach-contempt-settlement-preliminary-injunction-remains-dec-16-2026). Other states were not fully checked.
- Most prediction-market apps found are rated 17+.

**Similar apps**

- [Magic 8 Ball Prediction Market](https://apps.apple.com/us/app/id6766082462): uses Polymarket, launched May 2026, $2.99, one rating.
- [Pythia](https://apps.apple.com/us/app/id6776549138): AI analysis of Kalshi markets, launched June 2026, 18 ratings. Unknown whether Kalshi approved it.

**Possible income:** Kalshi announced [builder codes](https://news.kalshi.com/p/kalshi-solana-tokenized-predictions) that pay apps for trading volume, plus more than $2 million in grants. Rates and eligibility not found.

**Suggested approach:** ask permission to show non-sports odds and request the builder terms. If Kalshi agrees, add an optional "Ask the market" ball with no trading in the app.

## Still unknown

- Whether Mattel's trademark covers mobile software. Registration 4855754 may, but its owner was not confirmed.
- Whether anyone already offers friend-made balls.
- Whether v1.1 is Kalshi's current developer agreement. The live page did not load.
- Kalshi builder rates and eligibility.
- Polymarket's rules on commercial use of its data.

## Next steps to choose from

1. Build a friend-made ball prototype.
2. Draft a permission request to Kalshi.
