# Rite

A screen-time gating app: instead of a plain "you're over your limit" block, distracting apps are gated behind a short, deliberate ritual — so opening them becomes a choice, not a reflex.

## What it does

- **Ritual gate:** when you try to open a shielded app, you're first asked *why* (an intent tag), then must complete a **Rite** to proceed:
  - Breath, Cold, Body Double, Custom, QR, or Step rite
- **App shielding:** built on Apple's Screen Time API (`DeviceActivity`, `ManagedSettings` shield extensions) to actually block apps until a rite is completed
- **Journaling & stats:** logs completed rites and intents, with a stats view to see your patterns over time
- **Live Activity:** shows an active session/ritual in the Dynamic Island / Lock Screen
- **Wallet-style rewards** for consistency (`WalletManager`)

## Architecture

- **Rite** — main SwiftUI app (dashboard, onboarding, settings, stats, the rite gate itself)
- **RiteDeviceActivityExtension** — monitors device activity to trigger shields
- **RiteShieldConfigurationExtension** / **RiteShieldActionExtension** — customizes the Screen Time shield UI and handles the "unlock" action
- **RiteWidgetExtension** / **RiteLiveActivity** — home screen widget and Live Activity

Key services: `SessionManager`, `RiteStore`, `JournalManager`, `AuthorizationManager` (Screen Time permissions), `MotionRiteManager` (step/motion-based rites), `FocusScheduleManager`.
