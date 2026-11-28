import 'package:material_ui/material_ui.dart';

import 'names.dart';
import 'strings_ar.dart';
import 'strings_en.dart';

/// Lightweight EN/AR string table. All user-facing text goes through here.
class Strings {
  Strings(this.code);
  final String code;

  bool get isArabic => code == 'ar';
  bool get isRtl => isArabic;

  static const supportedCodes = ['en', 'ar'];

  /// Native language names, shown as-is in the language picker.
  static const nativeNames = {'en': 'English', 'ar': 'العربية'};

  static const Map<String, Map<String, String>> table = {
    'en': stringsEn,
    'ar': stringsAr,
  };

  static Strings of(BuildContext context) =>
      Strings(Localizations.localeOf(context).languageCode);

  Map<String, String> get _t => table[code] ?? stringsEn;

  String t(String key, [Map<String, String> args = const {}]) {
    var value = _t[key] ?? stringsEn[key] ?? key;
    args.forEach((k, v) => value = value.replaceAll('{$k}', v));
    return value;
  }

  /// Groups digits with commas: 1234567 -> 1,234,567.
  String group(int n) {
    final s = n.abs().toString();
    final buf = StringBuffer(n < 0 ? '-' : '');
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  /// 12345.5 -> "12,345.5"; whole numbers keep no decimals.
  String number(double v, [int decimals = 0]) {
    if (decimals == 0) return group(v.round());
    final fixed = v.abs().toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final whole = group(int.parse(parts[0]));
    return '${v < 0 ? '-' : ''}$whole.${parts[1]}';
  }

  /// Money in AUD, no decimals: 1234567 -> "A$1,234,567".
  String aud(double v) => 'A\$${number(v)}';

  String month(int m) => gregorianMonths[code]![m - 1];

  String date(DateTime d) => '${d.day} ${month(d.month)} ${d.year}';
}

extension Tr on BuildContext {
  Strings get s => Strings.of(this);
  String tr(String key, [Map<String, String> args = const {}]) =>
      Strings.of(this).t(key, args);
}
