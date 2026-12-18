// Pro cannot be bought without a RevenueCat key, so the app must not offer it.
// Committed, NOT run (no Flutter/Dart SDK in the agent environment).
import 'package:flutter_test/flutter_test.dart';
import 'package:electricianexam/core/purchases/purchase_service.dart';

void main() {
  test('purchases are unavailable with no key, so Pro is not for sale', () {
    expect(PurchaseService.instance.available, isFalse);
  });
}
