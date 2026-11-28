import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../config/iap_config.dart';

/// Wraps RevenueCat. Everything is best effort: when no key is configured,
/// the SDK is missing (tests) or the network fails, [isPro] stays false and
/// the app works as the free version.
class PurchaseService {
  PurchaseService._();
  static final PurchaseService instance = PurchaseService._();

  /// True when the "pro" entitlement is active (ads removed; saving, plans and sharing unlocked).
  final ValueNotifier<bool> isPro = ValueNotifier(false);
  bool _configured = false;
  bool get available => _configured;

  Future<void> init() async {
    final key = Platform.isIOS ? IAPConfig.iosKey : IAPConfig.androidKey;
    if (key.isEmpty) return;
    try {
      await Purchases.configure(PurchasesConfiguration(key));
      _configured = true;
      Purchases.addCustomerInfoUpdateListener(_apply);
      _apply(await Purchases.getCustomerInfo());
    } catch (e) {
      debugPrint('Purchases init skipped: $e');
    }
  }

  void _apply(CustomerInfo info) {
    isPro.value = info.entitlements.active.containsKey(IAPConfig.entitlement);
  }

  /// The packages to sell from the current offering: weekly, monthly and
  /// yearly subscriptions plus the lifetime purchase. Any can be null, and
  /// all are null when offerings are unavailable.
  Future<
    ({Package? weekly, Package? monthly, Package? yearly, Package? lifetime})
  >
  proPackages() async {
    if (!_configured) {
      return (weekly: null, monthly: null, yearly: null, lifetime: null);
    }
    try {
      final current = (await Purchases.getOfferings()).current;
      return (
        weekly: current?.weekly,
        monthly: current?.monthly,
        yearly: current?.annual,
        lifetime: current?.lifetime,
      );
    } catch (e) {
      debugPrint('Offerings unavailable: $e');
      return (weekly: null, monthly: null, yearly: null, lifetime: null);
    }
  }

  /// Returns true when the purchase finished and pro is active.
  Future<bool> buy(Package package) async {
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _apply(result.customerInfo);
      return isPro.value;
    } catch (e) {
      // User cancelled or the store failed: stay free.
      debugPrint('Purchase not completed: $e');
      return false;
    }
  }

  Future<bool> restore() async {
    if (!_configured) return false;
    try {
      _apply(await Purchases.restorePurchases());
    } catch (e) {
      debugPrint('Restore failed: $e');
    }
    return isPro.value;
  }
}
