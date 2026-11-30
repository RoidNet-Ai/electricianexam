import '../../core/data/questions_fundamentals.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/questions_protection.dart';
import '../../core/data/questions_methods.dart';
import '../../core/data/questions_grounding_loads.dart';
import '../../core/data/questions_motors_theory.dart';
import '../../core/data/questions_aptitude.dart';
import '../../core/exam/answer_layout.dart';
import '../../core/exam/exam.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_store.dart';

/// Every question in the bank, in stable order, with correct answers
/// spread evenly across the four slots.
final allQuestions = [
  for (var i = 0; i < _rawBank.length; i++) _rawBank[i].laidOut(i),
];

final _rawBank = <Question>[
  ...protectionQuestions,
  ...methodsQuestions,
  ...groundingQuestions,
  ...loadsQuestions,
  ...motorsQuestions,
  ...theoryQuestions,
  ...aptitudeQuestions,
  ...fundamentalsQuestions,
];

final _byId = {for (final q in allQuestions) q.id: q};

List<Question> byTopic(String topic) =>
    allQuestions.where((q) => q.topic == topic).toList();

/// Practice tab: topic cards with progress, the error notebook, and the
/// quiz flow.
class PracticePage extends ConsumerWidget {
  const PracticePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('practiceTitle'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                context.tr('practiceIntro', {
                  'count': '${allQuestions.length}',
                }),
                style: theme.textTheme.bodyMedium,
              ),
            ),
            for (final topic in topics) ...[
              _TopicCard(topic: topic, progress: state.progress[topic]),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.bookmark_added_outlined,
                  color: theme.colorScheme.error,
                ),
                title: Text(context.tr('errorNotebook')),
                subtitle: Text(
                  state.wrongIds.isEmpty
                      ? context.tr('errorEmpty')
                      : context.tr('errorNotebookSub', {
                          'count': '${state.wrongIds.length}',
                        }),
                ),
                trailing: state.wrongIds.isEmpty
                    ? null
                    : const Icon(Icons.chevron_right_rounded),
                onTap: state.wrongIds.isEmpty
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => QuizPage(
                            title: context.tr('startErrors'),
                            questions: [
                              for (final id in state.wrongIds) _byId[id]!,
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicCard extends ConsumerWidget {
  const _TopicCard({required this.topic, this.progress});

  final String topic;
  final TopicProgress? progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = byTopic(topic).length;
    final p = progress;
    return Card(
      child: ListTile(
        title: Text(context.tr('topic_$topic')),
        subtitle: Text(
          p == null || p.answered == 0
              ? context.tr('questionsCount', {'count': '$count'})
              : '${context.tr('questionsCount', {'count': '$count'})} · '
                    '${context.tr('answeredLine', {'answered': '${p.answered}', 'correct': '${p.correct}'})}',
        ),
        trailing: Icon(
          Icons.play_circle_outline_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => QuizPage(
              title: context.tr('topic_$topic'),
              questions: byTopic(topic),
            ),
          ),
        ),
      ),
    );
  }
}

/// Runs one set of questions: immediate feedback, explanation with the NEC
/// reference, then a result screen.
class QuizPage extends ConsumerStatefulWidget {
  const QuizPage({super.key, required this.title, required this.questions});

  final String title;
  final List<Question> questions;

  @override
  ConsumerState<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<QuizPage> {
  late final List<Question> _qs = List.of(widget.questions)..shuffle();
  int _index = 0;
  int? _picked;
  int _correct = 0;
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final code = context.s.code;

    if (_done) {
      final pct = _qs.isEmpty ? 0 : (_correct / _qs.length * 100).round();
      return Scaffold(
        appBar: AppBar(title: Text(context.tr('quizResultTitle'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  pct >= 70
                      ? Icons.emoji_events_outlined
                      : Icons.replay_rounded,
                  size: 56,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  context.tr('quizScore', {
                    'correct': '$_correct',
                    'total': '${_qs.length}',
                    'pct': '$pct',
                  }),
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  icon: const Icon(Icons.replay_rounded),
                  label: Text(context.tr('retake')),
                  onPressed: () => setState(() {
                    _qs.shuffle();
                    _index = 0;
                    _picked = null;
                    _correct = 0;
                    _done = false;
                  }),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final q = _qs[_index];
    final options = q.options(code);
    final answered = _picked != null;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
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
                child: _OptionTile(
                  label: options[i],
                  state: !answered
                      ? _OptionState.idle
                      : i == q.answer
                      ? _OptionState.correct
                      : i == _picked
                      ? _OptionState.wrong
                      : _OptionState.idle,
                  onTap: answered
                      ? null
                      : () {
                          final right = i == q.answer;
                          ref
                              .read(appProvider.notifier)
                              .recordAnswer(q.topic, q.id, right);
                          setState(() {
                            _picked = i;
                            if (right) _correct++;
                          });
                        },
                ),
              ),
            if (answered) ...[
              const SizedBox(height: 8),
              Card(
                color: _picked == q.answer
                    ? theme.colorScheme.primaryContainer
                    : theme.colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.tr(
                          _picked == q.answer
                              ? 'correctLabel'
                              : 'incorrectLabel',
                        ),
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${context.tr('explanationLabel')}: ${q.explain(code)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${context.tr('referenceLabel')}: ${q.ref}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => setState(() {
                  if (_index + 1 >= _qs.length) {
                    _done = true;
                  } else {
                    _index++;
                    _picked = null;
                  }
                }),
                child: Text(
                  context.tr(
                    _index + 1 >= _qs.length ? 'finishQuiz' : 'nextQuestion',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _OptionState { idle, correct, wrong }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (bg, border, icon) = switch (state) {
      _OptionState.correct => (
        theme.colorScheme.primaryContainer,
        theme.colorScheme.primary,
        Icons.check_circle_outline_rounded,
      ),
      _OptionState.wrong => (
        theme.colorScheme.errorContainer,
        theme.colorScheme.error,
        Icons.highlight_off_rounded,
      ),
      _OptionState.idle => (
        theme.colorScheme.surfaceContainerLow,
        theme.colorScheme.outlineVariant,
        null,
      ),
    };
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Icon(icon, size: 20, color: border),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
