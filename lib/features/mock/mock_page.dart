import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/exam/exam.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_store.dart';
import '../../core/widgets/save_share.dart';
import '../practice/practice_page.dart';

/// How long the mock exam runs and how many questions it draws.
const mockMinutes = 60;
const mockCount = 25;

/// Mock exam tab: intro + history, or a running exam, or the result.
class MockPage extends ConsumerWidget {
  const MockPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mocks = ref.watch(appProvider.select((s) => s.mocks));
    final theme = Theme.of(context);
    final s = context.s;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('mockTitle'))),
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
                      context.tr('mockDesc', {
                        'count': '$mockCount',
                        'minutes': '$mockMinutes',
                      }),
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      icon: const Icon(Icons.timer_outlined),
                      label: Text(context.tr('startMock')),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MockExamPage(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('mockHistory'),
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (mocks.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(context.tr('mockEmpty')),
                ),
              )
            else
              for (final m in mocks.take(20))
                Card(
                  child: ListTile(
                    leading: Icon(
                      mockPassed(m.pct)
                          ? Icons.emoji_events_outlined
                          : Icons.replay_rounded,
                      color: mockPassed(m.pct)
                          ? theme.colorScheme.primary
                          : theme.colorScheme.error,
                    ),
                    title: Text(
                      context.tr(
                        mockPassed(m.pct) ? 'mockPassed' : 'mockFailed',
                      ),
                    ),
                    subtitle: Text(
                      '${m.correct}/${m.total} · ${m.at.day} ${s.month(m.at.month)}',
                    ),
                    trailing: Text(
                      '${m.pct.round()}%',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// The running mock exam.
class MockExamPage extends ConsumerStatefulWidget {
  const MockExamPage({super.key});

  @override
  ConsumerState<MockExamPage> createState() => _MockExamPageState();
}

class _MockExamPageState extends ConsumerState<MockExamPage> {
  late final List<Question> _qs = (List.of(allQuestions)..shuffle())
      .take(mockCount)
      .toList();
  final _answers = <int, int>{}; // question index -> picked option
  int _index = 0;
  int _secondsLeft = mockMinutes * 60;
  Timer? _timer;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        _submit();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _submit() {
    if (_submitted) return;
    _timer?.cancel();
    final correct = <int>[
      for (var i = 0; i < _qs.length; i++)
        if (_answers[i] == _qs[i].answer) i,
    ];
    ref.read(appProvider.notifier).recordMock(_qs.length, correct.length);
    // Every answered question also counts toward topic progress.
    for (var i = 0; i < _qs.length; i++) {
      final picked = _answers[i];
      if (picked != null) {
        ref
            .read(appProvider.notifier)
            .recordAnswer(_qs[i].topic, _qs[i].id, picked == _qs[i].answer);
      }
    }
    setState(() => _submitted = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final code = context.s.code;
    final s = context.s;

    if (_submitted) {
      final correctCount = <int>[
        for (var i = 0; i < _qs.length; i++)
          if (_answers[i] == _qs[i].answer) i,
      ].length;
      final pct = _qs.isEmpty ? 0.0 : correctCount / _qs.length * 100;
      final byTopic = <String, List<bool>>{};
      for (var i = 0; i < _qs.length; i++) {
        final picked = _answers[i];
        if (picked == null) continue;
        (byTopic[_qs[i].topic] ??= []).add(picked == _qs[i].answer);
      }
      final shareText = StringBuffer()
        ..writeln('${s.t('shareMockTitle')} - ${s.t('appName')}')
        ..writeln('-' * 24)
        ..writeln(
          s.t('mockScoreLine', {
            'correct': '$correctCount',
            'total': '${_qs.length}',
            'pct': '${pct.round()}',
          }),
        )
        ..writeln(
          s.t(mockPassed(pct) ? 'mockPassed' : 'mockFailed'),
        );
      return Scaffold(
        appBar: AppBar(title: Text(context.tr('mockResultTitle'))),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Icon(
                mockPassed(pct)
                    ? Icons.emoji_events_outlined
                    : Icons.replay_rounded,
                size: 64,
                color: mockPassed(pct)
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
              const SizedBox(height: 8),
              Text(
                context.tr(mockPassed(pct) ? 'mockPassed' : 'mockFailed'),
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                context.tr('mockScoreLine', {
                  'correct': '$correctCount',
                  'total': '${_qs.length}',
                  'pct': '${pct.round()}',
                }),
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                context.tr('mockByTopic'),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              for (final e in byTopic.entries)
                Card(
                  child: ListTile(
                    dense: true,
                    title: Text(context.tr('topic_${e.key}')),
                    trailing: Text(
                      '${e.value.where((v) => v).length}/${e.value.length}',
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.share_outlined),
                      label: Text(context.tr('shareResult')),
                      onPressed: () =>
                          shareResultText(context, shareText.toString()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.replay_rounded),
                      label: Text(context.tr('retake')),
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const MockExamPage(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final q = _qs[_index];
    final options = q.options(code);
    final mins = (_secondsLeft ~/ 60).toString();
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            context.tr('timeLeft', {'minutes': mins, 'seconds': secs}),
          ),
          actions: [
            TextButton(
              onPressed: _submit,
              child: Text(context.tr('submitMock')),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(
                context.tr('questionNofM', {
                  'n': '${_index + 1}',
                  'total': '${_qs.length}',
                }),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(value: (_index + 1) / _qs.length),
              const SizedBox(height: 16),
              Text(
                q.stem(code),
                style: theme.textTheme.titleMedium?.copyWith(height: 1.45),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: _answers[_index] == i
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _answers[_index] = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _answers[_index] == i
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Text(
                          options[i],
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.35,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (_index > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _index--),
                        child: const Icon(Icons.chevron_left_rounded),
                      ),
                    ),
                  if (_index > 0) const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: () => setState(() {
                        if (_index + 1 < _qs.length) _index++;
                      }),
                      child: Text(context.tr('nextQuestion')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
