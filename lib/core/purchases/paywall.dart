import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../l10n/strings.dart';
import 'purchase_service.dart';

/// Bottom sheet that offers "Pro" once, priced from the store.
Future<void> showPaywall(BuildContext context) async {
  // No key, no store: never open a sheet that can only say the store is
  // unavailable. This app has no RevenueCat project behind its paywall yet.
  if (!PurchaseService.instance.available) return;
  final svc = PurchaseService.instance;
  final packages = await svc.proPackages();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _Paywall(packages: packages),
  );
}

const _planKeys = ['planWeekly', 'planMonthly', 'planYearly', 'planLifetime'];

/// Free-trial length in days for the selected plan, or null when the store
/// product itself carries no trial.
///
/// Trial rule: yearly 7 days, monthly 3 days, weekly and lifetime none.
/// The text is shown only when the product actually carries a trial, never
/// from the plan name alone: Google Play exposes the trial as the default
/// subscription option's free pricing phase, Apple as a zero-price
/// introductory offer. Weekly/lifetime never show trial text.
int? trialDaysForPlan(int planIndex, Package? package) {
  if (package == null || (planIndex != 1 && planIndex != 2)) return null;
  final product = package.storeProduct;
  final freePhase = product.defaultOption?.freePhase;
  final freePeriod = freePhase?.billingPeriod;
  if (freePhase != null && freePeriod != null) {
    final days = _periodDays(freePeriod.value, freePeriod.unit);
    if (days != null && days > 0) return days;
  }
  final intro = product.introductoryPrice;
  if (intro != null && intro.price == 0) {
    final days = _periodDays(
      intro.periodNumberOfUnits * intro.cycles,
      intro.periodUnit,
    );
    if (days != null && days > 0) return days;
  }
  return null;
}

int? _periodDays(int units, PeriodUnit unit) => switch (unit) {
  PeriodUnit.day => units,
  PeriodUnit.week => units * 7,
  PeriodUnit.month => units * 30,
  PeriodUnit.year => units * 365,
  _ => null,
};

class _Paywall extends StatefulWidget {
  const _Paywall({required this.packages});
  final ({
    Package? weekly,
    Package? monthly,
    Package? yearly,
    Package? lifetime,
  })
  packages;

  @override
  State<_Paywall> createState() => _PaywallState();
}

class _PaywallState extends State<_Paywall> {
  bool _busy = false;
  late int _selected;

  late final List<Package?> _plans = [
    widget.packages.weekly,
    widget.packages.monthly,
    widget.packages.yearly,
    widget.packages.lifetime,
  ];

  List<int> get _available => [
    for (var i = 0; i < _plans.length; i++)
      if (_plans[i] != null) i,
  ];

  @override
  void initState() {
    super.initState();
    final avail = _available;
    _selected = avail.contains(2) ? 2 : (avail.isEmpty ? -1 : avail.first);
  }

  Package? get _selectedPackage => _selected < 0 ? null : _plans[_selected];

  Future<void> _buy() async {
    final p = _selectedPackage;
    if (p == null) return;
    setState(() => _busy = true);
    final ok = await PurchaseService.instance.buy(p);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context);
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final ok = await PurchaseService.instance.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr(ok ? 'restoreDone' : 'restoreNone'))),
    );
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = _selectedPackage;
    final trialDays = trialDaysForPlan(_selected, p);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.workspace_premium_rounded,
              size: 44,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              context.tr('proTitle'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('proBody'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            for (final i in _available) ...[
              _Plan(
                title: context.tr(_planKeys[i]),
                price: _plans[i]!.storeProduct.priceString,
                selected: _selected == i,
                onTap: () => setState(() => _selected = i),
              ),
              const SizedBox(height: 8),
            ],
            if (_available.isNotEmpty) const SizedBox(height: 8),
            FilledButton(
              onPressed: _busy || p == null ? null : _buy,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: _busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        p == null
                            ? context.tr('storeUnavailable')
                            : trialDays != null
                            ? context.tr('proStartTrial', {
                                'days': '$trialDays',
                              })
                            : context.tr(
                                _selected == 3 ? 'proBuy' : 'proSubscribe',
                                {'price': p.storeProduct.priceString},
                              ),
                      ),
              ),
            ),
            if (p != null) ...[
              const SizedBox(height: 8),
              Text(
                trialDays != null
                    ? context.tr('proTrialDisclosure', {
                        'days': '$trialDays',
                        'price': p.storeProduct.priceString,
                      })
                    : _selected == 3
                    ? context.tr('proLifetimeDisclosure', {
                        'price': p.storeProduct.priceString,
                      })
                    : context.tr('proSubscribeDisclosure', {
                        'price': p.storeProduct.priceString,
                      }),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            TextButton(
              onPressed: _busy ? null : _restore,
              child: Text(context.tr('restorePurchases')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.tr('notNow')),
            ),
          ],
        ),
      ),
    );
  }
}

class _Plan extends StatelessWidget {
  const _Plan({
    required this.title,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String price;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? scheme.primary : scheme.outline,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(title)),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                price,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
