import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'app.dart';
import 'core/config/ad_config.dart';
import 'core/purchases/purchase_service.dart';
import 'core/state/app_store.dart';

/// Runs in the background so the first frame is never delayed.
Future<void> _startMonetisation() async {
  try {
    await PurchaseService.instance.init();
    if (PurchaseService.instance.isPro.value) return; // no ads, no consent
    // ATT first (iOS): delayed past first frame per store policy, no-op elsewhere.
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    // UMP consent comes first; ads only start when consent allows.
    final completer = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        completer.complete();
      },
      (_) => completer.complete(),
    );
    await completer.future;
    if (!await ConsentInformation.instance.canRequestAds()) return;
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        maxAdContentRating: AdConfig.maxAdContentRating,
        ageRestrictedTreatment: AgeRestrictedTreatment
            .unspecified, // general audience, no child/teen treatment
      ),
    );
    await MobileAds.instance.initialize();
    AdConfig.ready.value = true;
  } catch (e) {
    debugPrint('Monetisation init skipped: $e');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final initial = await loadInitialState();
  // Purchases first (so pro users never see ads), then consent, then ads.
  _startMonetisation();

  runApp(
    ProviderScope(
      overrides: [initialStateProvider.overrideWithValue(initial)],
      child: const ElectricianExamApp(),
    ),
  );
}
