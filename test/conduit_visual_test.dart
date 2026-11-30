// Visual check: scroll the Tools tab to the conduit fill card and capture it.
// Run: CONDUIT_SHOT=1 flutter test test/conduit_visual_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:electricianexam/app.dart';
import 'package:electricianexam/core/state/app_store.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'conduit fill card visible after scroll',
    skip: Platform.environment['CONDUIT_SHOT'] == null,
    (tester) async {
      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [initialStateProvider.overrideWithValue(const AppState())],
          child: RepaintBoundary(key: key, child: const ElectricianExamApp()),
        ),
      );
      await tester.pump(const Duration(seconds: 3));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      // Tools tab is the 5th destination.
      await tester.tap(find.byType(NavigationDestination).at(3));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(find.text('Electrical tools'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Conduit fill'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(find.text('Conduit fill'), findsOneWidget);
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 3);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('/tmp/conduit_card.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    },
  );
}
