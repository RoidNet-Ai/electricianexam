import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:electricianexam/core/l10n/strings_ar.dart';
import 'package:electricianexam/core/l10n/strings_en.dart';
import 'package:electricianexam/core/purchases/paywall.dart';

/// Trial disclosure guard (Muhammad, 2027-01-01): yearly 7-day and monthly
/// 3-day free trials, weekly/lifetime none. Trial text may appear only when
/// the selected store product actually carries a trial; otherwise the plain
/// subscribe/buy text shows. Never claim a trial unconditionally.
void main() {
  test('trial disclosure strings exist in EN and AR with placeholders', () {
    for (final table in [stringsEn, stringsAr]) {
      for (final key in [
        'planWeekly',
        'planMonthly',
        'planYearly',
        'planLifetime',
        'proSubscribe',
        'proBuy',
        'proStartTrial',
        'proTrialDisclosure',
        'proSubscribeDisclosure',
        'proLifetimeDisclosure',
      ]) {
        expect(table[key], isNotNull, reason: key);
        expect(table[key]!.trim(), isNotEmpty, reason: key);
      }
      expect(table['proStartTrial'], contains('{days}'));
      expect(table['proTrialDisclosure'], contains('{days}'));
      expect(table['proTrialDisclosure'], contains('{price}'));
      expect(table['proSubscribeDisclosure'], contains('{price}'));
      expect(table['proLifetimeDisclosure'], contains('{price}'));
    }
    // Auto-renew + cancel-before-trial-ends wording, both languages.
    expect(stringsEn['proTrialDisclosure'], contains('auto-renews'));
    expect(stringsEn['proTrialDisclosure'], contains('cancel'));
    expect(stringsEn['proTrialDisclosure'], contains('trial ends'));
    expect(stringsAr['proTrialDisclosure'], contains('يتجدد'));
    expect(stringsAr['proTrialDisclosure'], contains('تلقائيًا'));
    expect(stringsAr['proTrialDisclosure'], contains('الإلغاء'));
    expect(stringsAr['proTrialDisclosure'], contains('انتهاء التجربة'));
    // Plain (no-trial) text must not promise a trial.
    expect(stringsEn['proSubscribeDisclosure']!.toLowerCase(),
        isNot(contains('trial')));
    expect(stringsAr['proSubscribeDisclosure'], isNot(contains('تجربة')));
    expect(stringsEn['proLifetimeDisclosure']!.toLowerCase(),
        isNot(contains('trial')));
    expect(stringsAr['proLifetimeDisclosure'], isNot(contains('تجربة')));
  });

  test('no package means no trial for any plan', () {
    for (var i = 0; i < 4; i++) {
      expect(trialDaysForPlan(i, null), isNull, reason: 'plan $i');
    }
  });

  test('trial text is gated on the product carrying a trial', () {
    final src = File('lib/core/purchases/paywall.dart').readAsStringSync();
    // Presence is read from the store product, both stores.
    expect(src, contains('defaultOption?.freePhase'));
    expect(src, contains('introductoryPrice'));
    expect(src, contains('intro.price == 0'));
    // Weekly (0) and lifetime (3) can never show trial text.
    expect(src, contains('planIndex != 1 && planIndex != 2'));
    // CTA and disclosure choose trial wording only under trialDays != null,
    // with the plain subscribe/lifetime wording as the fallback.
    expect(src, contains('trialDays != null'));
    expect(src, contains("'proStartTrial'"));
    expect(src, contains("'proTrialDisclosure'"));
    expect(src, contains("'proSubscribeDisclosure'"));
    expect(src, contains("'proLifetimeDisclosure'"));
    final trialUses = RegExp(r"proStartTrial|proTrialDisclosure")
        .allMatches(src)
        .length;
    final gates = 'trialDays != null'.allMatches(src).length;
    expect(gates, greaterThanOrEqualTo(trialUses),
        reason: 'every trial string use needs its own trialDays gate');
  });
}
