# Electrician Exam Prep 2027 (electricianexam)

Journeyman electrician exam prep: 200 original practice questions (160 existing NEC code topics + 20 apprenticeship aptitude + 20 electrical fundamentals) with explanations and article references, timed mock exams (25 questions / 60 min, practice target at 70%), a quick NEC reference (ampacity, breakers, GFCI, grounding, box fill, burial, clearances, motor percentages), and electrical tools (voltage drop, conductor/breaker picker, dwelling load estimator, conduit fill per NEC Ch.9 values). An Electrical Basics section in the guide covers drawing symbols, circuit reading and load checks, with a licensed-electrician disclaimer. English and Arabic, fully offline, no account.

- Package: `com.roidnet.electricianexam`
- Platforms: Android, iOS
- Monetization: ads + RevenueCat subscriptions (`pro_weekly` / `pro_monthly` / `pro_yearly` / `pro_lifetime`); mock-history share gated behind Pro
- Data: on-device only (SharedPreferences), no network calls for study content

## Content integrity
- All 200 questions are original writing. Existing code items name NEC articles without reproducing Code text. Aptitude items are original arithmetic and reading practice; the 20 new fundamentals items cite the fetched DOE handbook.
- Numeric facts (ampacity Table 310.16, standard OCPD ratings 240.6(A), dwelling demand Table 220.45, K=12.9 circular-mil constants) are machine-verified in `test/exam_test.dart`.
- Sources: NFPA 70 page (current edition status) and ampacity cross-check URL are kept in `lib/features/guide/guide_page.dart` and code comments. The existing code bank has mixed historical references and needs a separate current-edition audit; the Guide explicitly tells learners to verify their adopted edition.

## Local checks
```
flutter pub get
dart analyze
flutter test
```
Store screenshot frames: `STORE_SHOTS=1 flutter test test/store_screenshots_test.dart`

## Build
CI signs Android via `KEYSTORE_*` repo secrets and ships APKs through the Telethon Telegram flow (`TELEGRAM_*` secrets). RC keys come from `RC_ANDROID_KEY` / `RC_IOS_KEY` via dart-define. No GitHub Actions builds are run by default; commits carry `[skip ci]`.

## Electrical fundamentals growth

20 original EN/AR theory items added from the fetched DOE Electrical Science Volume 2, DC Circuits module: https://www.energy.gov/documents/doe-hdbk-1011-92vol2 . Covers inductance, capacitance, series/parallel combinations and time constants. New items cite the source individually; no NEC text added. Existing code questions and tools were not re-audited for current edition compliance. Arabic is machine-written and needs native proofreading.

The app now labels mock timing/scoring as practice settings rather than official exam rules. Longest-correct guard passes in both languages (EN 89/200, AR 89/200). Local analyze and 29 tests pass; two optional visual tests are skipped normally, and store screenshots were run separately and checked in EN/AR. The initial screenshot run logged a Firebase initialization warning. Rebase incorporated an existing remote change removing the unused Firebase placeholders; final gates and screenshots were re-run on that state.
