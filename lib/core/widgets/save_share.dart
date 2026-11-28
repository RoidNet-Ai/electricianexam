import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'pro_gate.dart';

/// Pro-gated share of a plain-text result.
Future<void> shareResultText(BuildContext context, String text) async {
  if (!await requirePro(context)) return;
  if (!context.mounted) return;
  final box = context.findRenderObject() as RenderBox?;
  SharePlus.instance.share(
    ShareParams(
      text: text,
      sharePositionOrigin: box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size,
    ),
  );
}
