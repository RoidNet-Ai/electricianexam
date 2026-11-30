# Electrician Exam Prep 2027 (electricianexam)

Journeyman electrician exam prep: 180 original practice questions (160 NEC code topics + 20 apprenticeship aptitude) with explanations and article references, timed mock exams (25 questions / 60 min, pass at 70%), a quick NEC reference (ampacity, breakers, GFCI, grounding, box fill, burial, clearances, motor percentages), and electrical tools (voltage drop, conductor/breaker picker, dwelling load estimator, conduit fill per NEC Ch.9 values). An Electrical Basics section in the guide covers drawing symbols, circuit reading and load checks, with a licensed-electrician disclaimer. English and Arabic, fully offline, no account.

- Package: `com.roidnet.electricianexam`
- Platforms: Android, iOS
- Monetization: ads + RevenueCat subscriptions (`pro_weekly` / `pro_monthly` / `pro_yearly` / `pro_lifetime`); mock-history share gated behind Pro
- Data: on-device only (SharedPreferences), no network calls for study content

## Content integrity
- All 180 questions are original writing; explanations cite the NEC article (e.g. 240.4(D), Table 310.16) without reproducing Code text (NFPA copyright).
- Numeric facts (ampacity Table 310.16, standard OCPD ratings 240.6(A), dwelling demand Table 220.45, K=12.9 circular-mil constants) are machine-verified in `test/exam_test.dart`.
- Sources: NFPA 70 page (current edition status) and ampacity cross-check URL are kept in `lib/features/guide/guide_page.dart` and code comments. Questions stick to rules stable across cycles; the Guide covers edition verification with the licensing board.

## Local checks
```
flutter pub get
dart analyze
flutter test
```
Store screenshot frames: `STORE_SHOTS=1 flutter test test/store_screenshots_test.dart`

## Build
CI signs Android via `KEYSTORE_*` repo secrets and ships APKs through the Telethon Telegram flow (`TELEGRAM_*` secrets). RC keys come from `RC_ANDROID_KEY` / `RC_IOS_KEY` via dart-define. No GitHub Actions builds are run by default; commits carry `[skip ci]`.
