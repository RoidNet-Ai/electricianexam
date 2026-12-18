import 'package:material_ui/material_ui.dart';

import '../purchases/paywall.dart';
import '../purchases/purchase_service.dart';

/// Returns true when the user has Pro. Otherwise shows the paywall and
/// returns whether the purchase succeeded.
Future<bool> requirePro(BuildContext context) async {
  // Nothing can be bought without a RevenueCat key, so Pro features stay open
  // rather than locking users out of something unbuyable, and no paywall is
  // shown (see showPaywall and settings_page).
  if (!PurchaseService.instance.available) return true;
  if (PurchaseService.instance.isPro.value) return true;
  await showPaywall(context);
  return PurchaseService.instance.isPro.value;
}
