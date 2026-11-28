import 'package:material_ui/material_ui.dart';

import '../purchases/paywall.dart';
import '../purchases/purchase_service.dart';

/// Returns true when the user has Pro. Otherwise shows the paywall and
/// returns whether the purchase succeeded.
Future<bool> requirePro(BuildContext context) async {
  if (PurchaseService.instance.isPro.value) return true;
  await showPaywall(context);
  return PurchaseService.instance.isPro.value;
}
