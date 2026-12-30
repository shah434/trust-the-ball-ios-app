# Trust the Ball

*When in doubt, ask the ball.*

A native SwiftUI iOS decision-maker and Magic 8-Ball experience built around tactile physics, CoreHaptics, and 100% on-device privacy.

## Features
- **Classic Mode:** Type any question (`"Ask anything..."`) and shake your iPhone, tap the sphere, or press **SHAKE OR TAP** for a direct Yes / No / Maybe verdict.
- **Feeling Lucky Mode:** 84 curated prompts across *Night Out & Dates*, *Life & Food*, and *Culture & Moments* with on-device taste weighting that adapts to weekday vs. evening/weekend use.
- **Best of 3 & Best of 5 Escalation:** Settle close calls with **Best 2 out of 3** and **Best of 5** tie-breaker series.
- **Tactile Sphere & Motion:**
  - 30 Hz CoreMotion gravity parallax across the studio sheen, internal fluid churn, and porthole readout.
  - 3 randomized roll physics styles (`Pendulum Slosh`, `Deep Submerge`, `Mechanical Detent`) with `±60–100°` outer shell twist and hold-to-charge haptics.
  - Smart shake suppression when typing, in Settings, mid-roll, or resting flat on a table.
- **6 Paired Skins & Locked Trims:** *Prussian Slate* (Ice Blue), *Bakelite* (Warm Bronze), *Amber* (Warm Bronze), *Jade* (Seafoam Mint), *Oxblood* (Rose Gold), and *Pearl* (Platinum)—each with 70% ball-matched ambient lighting, Day/Night pairing, and seasonal atmosphere (`Snow`, `Leaves`, `Rain`, `Off`).
- **Share Cards:** Generates `1080×1350` ruling cards locally via `ImageRenderer` with zero tracking metadata.
- **100% Offline & Private:** Zero accounts, zero analytics, zero network calls. All preferences stay in local `UserDefaults`.

## Requirements & Building
- **Platform:** iOS 17.0+ (iPhone)
- **Tools:** Xcode 15+ / Swift 5+
- Open `TrustTheBall.xcodeproj`, select a simulator or device, and press **Cmd + R**.

## Support & Privacy
- [Support](docs/support.html) · [Privacy Policy](docs/privacy.html) · [Issues](https://github.com/shah434/trust-the-ball-ios-app/issues)
