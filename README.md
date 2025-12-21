# Still: Minimal Habit Stacker

Still is a Zen-inspired productivity app built to help users build daily focus through "Habit Stacking" without the digital noise of traditional trackers.

## Table of Contents

- [Project Philosophy](#-project-philosophy)
- [Technical Stack](#-technical-stack)
- [User Flow](#-user-flow)
- [Monetization & Points Logic](#-monetization--points-logic)
- [Project Structure](#-project-structure-proposed)
- [Development Guidelines](#-development-guidelines-for-ai-agents)
- [Phase 1 Features](#-phase-1-features-mvp)

## 🍃 Project Philosophy
Minimalism First: No cluttered UIs, loud colors, or aggressive alerts.
Intentional Interaction: Uses "Long Press" gestures to mimic a mindful breath.
Positive Reinforcement: Users earn "Focus Points" for consistency, which they can use to control their own ad experience.
Trust-Based Growth: 100% Ad-free for the first 7 days to build user loyalty.

## 🛠 Technical Stack
Framework: Flutter (Cross-platform iOS/Android)
Local Database: Hive (NoSQL, ultra-fast local storage)
Cloud/Push: Firebase (Cloud Messaging for "Gentle Nudges")
State Management: Provider or Riverpod (Planned)
Monetization: Google AdMob (Banner + Rewarded Video)
Design System: Zen Minimalist (Hex: #F9F9F9 Background, #8FBC8F Sage Green Accent)

## 🗺 User Flow
Onboarding: 3-click setup (Focus Area → First Stack → Notification Permission).
Dashboard: Daily view of "Habit Cards" (Trigger → Action).
Completion: Long-press (1.5s) to complete a habit + Haptic feedback.
Zen Garden: Reward shop where "Focus Points" are redeemed for Ad-Free days.
Success State: Daily completion screen with randomized Zen quotes.

## 💰 Monetization & Points Logic
Grace Period: No ads for the first 7 days post-install.
Focus Points (FP):
+20 FP: Complete a habit.
+100 FP: Daily streak milestone.
+50 FP: Watch "Zen Break" (Rewarded Ad).
Redemption: * 150 FP: 24 Hours Ad-Free.
800 FP: 7 Days Ad-Free.
Streak Guard: Watch a rewarded ad to "freeze" a streak if a day is missed.

## 📂 Project Structure (Proposed)

Plaintext

```
lib/
├── models/          # Hive TypeAdapters (Habit, UserProfile)
├── screens/         # Dashboard, ZenGarden, Onboarding
├── widgets/         # HabitCard (LongPress logic), ZenButton
├── services/        # NotificationService, AdManager, HiveService
├── theme/           # ZenColorPalette, Typography
└── main.dart        # Initialization (Hive, Firebase, AdMob)
```

# The "Still" Core Palette

```
| Element           | Hue         | Hex Code | Visual  Feeling         |
|----------------------------------------------------------------------|
| Primary Accent    | Sage Green  | #8FBC8F  | The leaf, growth, and focus points 🍃                               |
| Background        | Paper White | #F9F9F9  | Clean, breathable space; not blinding                               |
| Text (Primary)    | Charcoal    | #2D2D2D  | High contrast for clarity, but softer than pure black               |
| Text (Secondary)  | Mist Grey   | #A9A9A9  | For “After I…” triggers and completed states                        |
| Card Surface      | Pure White  | #FFFFFF  | Creates a subtle “lift” from the background                          |

```

## 📜 Development Guidelines for AI Agents
When assisting with this project, please adhere to:
Design Constraint: Avoid borders and heavy shadows. Use whitespace and soft typography.
UX Constraint: Every interaction should feel "slow" and "calm." Use HapticFeedback.mediumImpact() for successes.
Code Quality: Keep functions modular. Use Hive for all persistent data to ensure the app works offline.
Voice: All UI text must be lowercase or sentence case. No shouting (caps), no exclamation marks.

## 🚀 Phase 1 Features (MVP)
[ ] Hive Local Storage Integration
[ ] Long-press Habit Card Animation
[ ] 7-day Ad-logic Gate
[ ] Focus Point Accumulation Logic
[ ] Habit Library (Presets)
