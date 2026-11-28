/// In-app purchase configuration (RevenueCat).
///
/// Pro removes ads and unlocks saving scenarios and result sharing. The four
/// products ([proWeeklyId], [proMonthlyId], [proYearlyId], [proLifetimeId])
/// are priced in the stores, never in code; the RevenueCat offering drives
/// which are shown and at what price, so prices can change without an update.
///
/// RevenueCat public SDK keys are NOT stored in the repo. Pass them at build
/// time: --dart-define=RC_ANDROID_KEY=... --dart-define=RC_IOS_KEY=...
/// Without a key purchases are simply unavailable and ads show as normal.
class IAPConfig {
  static const String proWeeklyId = 'com.roidnet.electricianexam.pro_weekly';
  static const String proMonthlyId =
      'com.roidnet.electricianexam.pro_monthly';
  static const String proYearlyId = 'com.roidnet.electricianexam.pro_yearly';
  static const String proLifetimeId =
      'com.roidnet.electricianexam.pro_lifetime';
  static const String entitlement = 'pro';

  static const String androidKey = String.fromEnvironment(
    'RC_ANDROID_KEY',
    defaultValue: '',
  );
  static const String iosKey = String.fromEnvironment(
    'RC_IOS_KEY',
    defaultValue: '',
  );
}
