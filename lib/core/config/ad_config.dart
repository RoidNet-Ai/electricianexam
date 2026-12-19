import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// AdMob configuration. Only the banner format is used by the app.
///
/// Debug and profile builds always use Google's public sample unit ids, so
/// development never serves or clicks real ads. Release builds use the real
/// ids. The AdMob app ids live in the Android manifest placeholders
/// (android/app/build.gradle.kts) and ios/Flutter/*.xcconfig.
class AdConfig {
  static bool get adsEnabled => isConfigured;

  // Real banner unit ids are passed at build time with
  // --dart-define=ADMOB_BANNER_ANDROID=... and ADMOB_BANNER_IOS=...
  // Until they exist, release builds fall back to Google's sample units.
  static const String _bannerAndroidReal = String.fromEnvironment(
    'ADMOB_BANNER_ANDROID',
    defaultValue: '',
  );
  static const String _bannerIosReal = String.fromEnvironment(
    'ADMOB_BANNER_IOS',
    defaultValue: '',
  );

  static String get bannerUnitId {
    if (Platform.isIOS) {
      return _bannerIosReal;
    }
    return _bannerAndroidReal;
  }

  static const String maxAdContentRating = 'G';

  /// Set true once the Mobile Ads SDK finished initialising (see main.dart).
  static final ValueNotifier<bool> ready = ValueNotifier(false);
  /// True only when a real unit id is configured for this build. There is no
  /// test-id fallback: without a real unit the app shows no ads at all.
  static bool get isConfigured => bannerUnitId.isNotEmpty;

}
