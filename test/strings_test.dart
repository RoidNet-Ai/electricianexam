import 'package:flutter_test/flutter_test.dart';
import 'package:electricianexam/core/l10n/strings_ar.dart';
import 'package:electricianexam/core/l10n/strings_en.dart';

void main() {
  test('EN and AR cover exactly the same keys', () {
    final missing = stringsEn.keys.toSet().difference(stringsAr.keys.toSet());
    final extra = stringsAr.keys.toSet().difference(stringsEn.keys.toSet());
    expect(missing, isEmpty, reason: 'missing in AR: $missing');
    expect(extra, isEmpty, reason: 'extra in AR: $extra');
  });

  test('no placeholder mismatches between EN and AR', () {
    final ph = RegExp(r'\{(\w+)\}');
    for (final key in stringsEn.keys) {
      final en = ph.allMatches(stringsEn[key]!).map((m) => m[1]).toSet();
      final ar = ph.allMatches(stringsAr[key]!).map((m) => m[1]).toSet();
      expect(ar, en, reason: key);
    }
  });

  test('no empty values', () {
    for (final e in stringsEn.entries.followedBy(stringsAr.entries)) {
      expect(e.value.trim(), isNotEmpty, reason: e.key);
    }
  });
}
