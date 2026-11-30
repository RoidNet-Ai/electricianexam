import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/exam/exam.dart';
import '../../core/data/conduit_fill.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_store.dart';

/// Tools tab: voltage drop, conductor+breaker picker, dwelling load estimate.
class ToolsPage extends ConsumerWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(appProvider.select((s) => s.toolsForm));
    final theme = Theme.of(context);
    final s = context.s;

    final vd = form.threePhase
        ? voltageDropThreePhase(
            amps: form.amps,
            oneWayFeet: form.feet,
            size: form.size,
          )
        : voltageDropSinglePhase(
            amps: form.amps,
            oneWayFeet: form.feet,
            size: form.size,
          );
    final vdPct = vd / form.voltage * 100;

    // Ampacity picker mirrors the exam rule: 125% for continuous loads,
    // then the smallest 75 C copper conductor and the standard breaker.
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('toolsTitle'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.tr('vdTitle'),
                      style: theme.textTheme.titleSmall,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.tr('vdAmps', {'amps': s.number(form.amps)}),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Slider(
                            value: form.amps.clamp(1, 200),
                            min: 1,
                            max: 200,
                            divisions: 199,
                            onChanged: (v) => ref
                                .read(appProvider.notifier)
                                .setToolsForm(form.copyWith(amps: v)),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.tr('vdFeet', {'feet': s.number(form.feet)}),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Slider(
                            value: form.feet.clamp(10, 500),
                            min: 10,
                            max: 500,
                            divisions: 49,
                            onChanged: (v) => ref
                                .read(appProvider.notifier)
                                .setToolsForm(form.copyWith(feet: v)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('vdSize'),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final size in ampacityCu75.keys.take(13))
                          ChoiceChip(
                            label: Text(size),
                            selected: form.size == size,
                            onSelected: (_) => ref
                                .read(appProvider.notifier)
                                .setToolsForm(form.copyWith(size: size)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final v in [120.0, 208.0, 240.0, 277.0, 480.0])
                          ChoiceChip(
                            label: Text('${v.round()} V'),
                            selected: form.voltage == v,
                            onSelected: (_) => ref
                                .read(appProvider.notifier)
                                .setToolsForm(form.copyWith(voltage: v)),
                          ),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.tr('vdPhase')),
                      value: form.threePhase,
                      onChanged: (v) => ref
                          .read(appProvider.notifier)
                          .setToolsForm(form.copyWith(threePhase: v)),
                    ),
                    const Divider(),
                    Text(
                      '${context.tr('vdDrop')}: ${s.number(vd, 1)} V · '
                      '${context.tr('vdPercent', {'pct': s.number(vdPct, 1), 'volts': s.number(form.voltage)})}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: vdPct <= 3
                            ? theme.colorScheme.primary
                            : theme.colorScheme.error,
                      ),
                    ),
                    Text(
                      context.tr(vdPct <= 3 ? 'vdOk' : 'vdOver'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const _AmpacityCard(),
            const SizedBox(height: 8),
            const _LoadCard(),
            const SizedBox(height: 12),
            const _ConduitFillCard(),
          ],
        ),
      ),
    );
  }
}

class _AmpacityCard extends ConsumerWidget {
  const _AmpacityCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(appProvider.select((s) => s.toolsForm));
    final theme = Theme.of(context);
    final s = context.s;
    // Reuse the amps slider value; continuous loads size at 125%.
    final required = form.amps * 1.25;
    final wire = minCopperSize75(required);
    final breaker = nextStandardBreaker(required);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.tr('ampTitle'), style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              context.tr('ampLoad', {'amps': s.number(form.amps)}),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Divider(),
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('ampWire')),
              trailing: Text(
                wire == null ? '-' : '$wire AWG Cu',
                style: theme.textTheme.titleMedium,
              ),
            ),
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('ampBreaker')),
              trailing: Text(
                breaker == null ? '-' : '$breaker A',
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadCard extends ConsumerStatefulWidget {
  const _LoadCard();

  @override
  ConsumerState<_LoadCard> createState() => _LoadCardState();
}

class _LoadCardState extends ConsumerState<_LoadCard> {
  double _sqft = 2000;
  double _rangeKw = 12;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.s;

    // Standard method (NEC 220): lighting + 2 small appliance + laundry,
    // demand per Table 220.45, range demand per Table 220.55 column C
    // (one range to 12 kW = 8 kW; +400 W per kW over 12).
    final general = dwellingLightingVA(_sqft) + 2 * 1500 + 1500;
    final demanded = dwellingDemandVA(general);
    final rangeVA = _rangeKw <= 12 ? 8000.0 : 8000 + (_rangeKw - 12) * 400;
    final totalVA = demanded + rangeVA;
    final serviceAmps = totalVA / 240;
    final breaker = nextStandardBreaker(serviceAmps);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.tr('loadTitle'), style: theme.textTheme.titleSmall),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('loadSqft', {'sqft': s.number(_sqft)}),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Slider(
                    value: _sqft,
                    min: 500,
                    max: 5000,
                    divisions: 45,
                    onChanged: (v) => setState(() => _sqft = v),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${context.tr('loadRange')}: ${s.number(_rangeKw)}',
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Slider(
                    value: _rangeKw,
                    min: 0,
                    max: 20,
                    divisions: 20,
                    onChanged: (v) => setState(() => _rangeKw = v),
                  ),
                ),
              ],
            ),
            const Divider(),
            Text(
              '${context.tr('loadResult')}: '
              '${context.tr('loadAmps', {'amps': s.number(serviceAmps, 1)})}'
              '${breaker == null ? '' : ' · ${s.number(breaker.toDouble())} A'}',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              context.tr('loadNote'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Conduit fill: how many same-size conductors fit at the 40% over-two rule.
class _ConduitFillCard extends ConsumerStatefulWidget {
  const _ConduitFillCard();

  @override
  ConsumerState<_ConduitFillCard> createState() => _ConduitFillCardState();
}

class _ConduitFillCardState extends ConsumerState<_ConduitFillCard> {
  String _type = conduitAreas.keys.first;
  String _insulation = conductorAreas.keys.first;
  String _wire = conductorAreas.values.first.keys.elementAt(1); // 12 AWG

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.s;
    final wires = conductorAreas[_insulation]!.keys.toList();
    if (!wires.contains(_wire)) _wire = wires.first;

    Widget chips(
      List<String> options,
      String selected,
      void Function(String) pick,
    ) => Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final o in options)
          ChoiceChip(
            label: Text(o),
            selected: selected == o,
            onSelected: (_) => setState(() => pick(o)),
          ),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.tr('cfTitle'), style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Text(context.tr('cfType'), style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            chips(conduitAreas.keys.toList(), _type, (v) => _type = v),
            const SizedBox(height: 8),
            Text(context.tr('cfInsulation'), style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            chips(
              conductorAreas.keys.toList(),
              _insulation,
              (v) => _insulation = v,
            ),
            const SizedBox(height: 8),
            Text(context.tr('cfWire'), style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            chips(wires, _wire, (v) => _wire = v),
            const Divider(height: 24),
            Text(context.tr('cfResult'), style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            for (var i = 0; i < tradeSizes.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${tradeSizes[i]} in'),
                    Text(
                      s.number(
                        maxFillOverTwo(
                          _type,
                          tradeSizes[i],
                          _insulation,
                          _wire,
                        ).toDouble(),
                      ),
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Text(
              context.tr('cfNote'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
