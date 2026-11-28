// Renders the store screenshots for every language.
//
//   STORE_SHOTS=1 flutter test test/store_screenshots_test.dart
//
// Output: build/store_shots/<language>/<n>.png at 1290x2796. The app fonts come
// from the bundled assets. Noto Sans stands in for the system font (set
// FONT_DIR if it is not in /usr/share/fonts/truetype/noto).
// SHOT_LANGS=en,ar limits the languages.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:electricianexam/app.dart';
import 'package:electricianexam/core/l10n/strings.dart';
import 'package:electricianexam/core/state/app_store.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(p).readAsBytesSync())),
    );
  }
  await loader.load();
}

void main() {
  testWidgets(
    'store screenshots',
    skip: Platform.environment['STORE_SHOTS'] == null,
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final noto =
          Platform.environment['FONT_DIR'] ?? '/usr/share/fonts/truetype/noto';
      final sdk =
          Platform.environment['FLUTTER_ROOT'] ??
          '${Platform.environment['HOME']}/flutter';
      await _font('MaterialIcons', [
        '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ]);
      const bundled = {
        'Almarai': [
          'almarai/Almarai-Light',
          'almarai/Almarai-Regular',
          'almarai/Almarai-Bold',
          'almarai/Almarai-ExtraBold',
        ],
        'NotoNaskhArabic': [
          'noto/NotoNaskhArabic-Regular',
          'noto/NotoNaskhArabic-Bold',
        ],
      };
      for (final e in bundled.entries) {
        final l = FontLoader(e.key);
        for (final f in e.value) {
          l.addFont(rootBundle.load('assets/fonts/$f.ttf'));
        }
        await l.load();
      }
      await _font('Roboto', [
        '$noto/NotoSans-Regular.ttf',
        '$noto/NotoSans-Bold.ttf',
      ]);

      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            initialStateProvider.overrideWithValue(const AppState()),
          ],
          child: RepaintBoundary(key: key, child: const ElectricianExamApp()),
        ),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ElectricianExamApp)),
      );
      final ctrl = container.read(appProvider.notifier);

      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
      }

      Future<void> shoot(String lang, int n) async {
        await settle();
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 3);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File('build/store_shots/$lang/$n.png')
            ..createSync(recursive: true);
          file.writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }

      Future<void> tab(int i) async {
        await tester.tap(find.byType(NavigationDestination).at(i));
        await settle();
      }

      await tester.pump(const Duration(seconds: 3));
      await settle();

      final only = Platform.environment['SHOT_LANGS']?.split(',');
      for (final lang in Strings.supportedCodes) {
        if (only != null && !only.contains(lang)) continue;
        ctrl.setLocale(lang);
        await tab(0);
        await shoot(lang, 1);
        await tab(1);
        await shoot(lang, 2);
        await tab(2);
        await shoot(lang, 3);
        await tab(3);
        await shoot(lang, 4);
        await tab(4);
        await shoot(lang, 5);
        ctrl.setTheme('dark');
        await tab(0);
        await shoot(lang, 6);
        await tab(1);
        await shoot(lang, 7);
        await tab(2);
        await shoot(lang, 8);
        await tab(3);
        await shoot(lang, 9);
        await tab(4);
        await shoot(lang, 10);
        ctrl.setTheme('system');
      }
    },
  );
}
