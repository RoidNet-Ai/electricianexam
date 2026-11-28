/// Parses a typed number. Accepts Arabic-Indic digits and a comma decimal
/// mark. Returns 0 for empty or invalid text.
double parseNum(String text) {
  final buf = StringBuffer();
  for (final c in text.runes) {
    if (c >= 0x0660 && c <= 0x0669) {
      buf.writeCharCode(0x30 + c - 0x0660);
    } else if (c >= 0x06F0 && c <= 0x06F9) {
      buf.writeCharCode(0x30 + c - 0x06F0);
    } else if (c == 0x066B || c == 0x2C /* , */ ) {
      buf.write('.');
    } else {
      buf.writeCharCode(c);
    }
  }
  return double.tryParse(buf.toString().trim()) ?? 0;
}

/// Text for a number field: empty for zero, no trailing ".0".
String numText(double v) {
  if (v == 0) return '';
  return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
}
