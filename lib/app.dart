import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/strings.dart';
import 'core/services/app_update_service.dart';
import 'core/state/app_store.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/ad_slot.dart';
import 'features/code/code_page.dart';
import 'features/guide/guide_page.dart';
import 'features/mock/mock_page.dart';
import 'features/practice/practice_page.dart';
import 'features/settings/settings_page.dart';
import 'features/splash/splash_page.dart';
import 'features/tools/tools_page.dart';

/// Brand accent: high-voltage yellow-amber, distinct from other RoidNet apps.
const _accent = Color(0xFFF2A71B);

final _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/home', builder: (_, _) => const PracticePage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/mock', builder: (_, _) => const MockPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/code', builder: (_, _) => const CodePage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/tools', builder: (_, _) => const ToolsPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/guide', builder: (_, _) => const GuidePage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (_, _) => const SettingsPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);

class ElectricianExamApp extends ConsumerWidget {
  const ElectricianExamApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final systemLocale = View.of(context).platformDispatcher.locale;
    final effectiveCode = app.localeCode == 'system'
        ? systemLocale.languageCode
        : app.localeCode;
    final locale = app.localeCode == 'system' ? null : Locale(app.localeCode);
    final lang = Strings.supportedCodes.contains(effectiveCode)
        ? effectiveCode
        : 'en';
    final mode = switch (app.themeCode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      onGenerateTitle: (context) => context.tr('appName'),
      locale: locale,
      supportedLocales: [for (final c in Strings.supportedCodes) Locale(c)],
      localeResolutionCallback: (l, supported) {
        if (l != null && Strings.supportedCodes.contains(l.languageCode)) {
          return Locale(l.languageCode);
        }
        return const Locale('en');
      },
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      themeMode: mode,
      theme: appTheme(Brightness.light, _accent, lang: lang),
      darkTheme: appTheme(Brightness.dark, _accent, lang: lang),
    );
  }
}

class _Shell extends ConsumerStatefulWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<_Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<_Shell> {
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    // Remote update check runs on the mounted home screen, never in Splash.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppUpdateService.instance.checkForUpdates(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    return PopScope(
      canPop: shell.currentIndex != 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (shell.currentIndex != 0) {
          shell.goBranch(0);
          return;
        }
        // Double-tap back to exit on the home tab (RoidNet standard).
        final now = DateTime.now();
        if (_lastBackPress == null ||
            now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
          _lastBackPress = now;
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(context.tr('pressBackAgain')),
                duration: const Duration(seconds: 2),
              ),
            );
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AdSlot(),
            NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.quiz_outlined),
                  selectedIcon: const Icon(Icons.quiz_rounded),
                  label: context.tr('tabPractice'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.timer_outlined),
                  selectedIcon: const Icon(Icons.timer_rounded),
                  label: context.tr('tabMock'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.electric_bolt_outlined),
                  selectedIcon: const Icon(Icons.electric_bolt_rounded),
                  label: context.tr('tabCode'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.calculate_outlined),
                  selectedIcon: const Icon(Icons.calculate_rounded),
                  label: context.tr('tabTools'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.menu_book_outlined),
                  selectedIcon: const Icon(Icons.menu_book_rounded),
                  label: context.tr('tabGuide'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings_rounded),
                  label: context.tr('tabSettings'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
