import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Per-topic practice progress.
class TopicProgress {
  const TopicProgress({this.answered = 0, this.correct = 0});

  final int answered;
  final int correct;

  Map<String, dynamic> toJson() => {'a': answered, 'c': correct};
  factory TopicProgress.fromJson(Map<String, dynamic> j) => TopicProgress(
    answered: (j['a'] as num?)?.toInt() ?? 0,
    correct: (j['c'] as num?)?.toInt() ?? 0,
  );
}

/// One finished mock exam.
class MockResult {
  const MockResult({
    required this.id,
    required this.at,
    required this.total,
    required this.correct,
  });

  final String id;
  final DateTime at;
  final int total;
  final int correct;

  double get pct => total == 0 ? 0 : correct / total * 100;

  Map<String, dynamic> toJson() => {
    'id': id,
    'at': at.toIso8601String(),
    'total': total,
    'correct': correct,
  };

  factory MockResult.fromJson(Map<String, dynamic> j) => MockResult(
    id: '${j['id']}',
    at: DateTime.tryParse('${j['at']}') ?? DateTime.now(),
    total: (j['total'] as num?)?.toInt() ?? 0,
    correct: (j['correct'] as num?)?.toInt() ?? 0,
  );
}

/// Voltage-drop tool inputs (persisted so the tool reopens as left).
class ToolsForm {
  const ToolsForm({
    this.amps = 20,
    this.feet = 100,
    this.size = '12',
    this.threePhase = false,
    this.voltage = 120,
  });

  final double amps;
  final double feet;
  final String size;
  final bool threePhase;
  final double voltage;

  ToolsForm copyWith({
    double? amps,
    double? feet,
    String? size,
    bool? threePhase,
    double? voltage,
  }) => ToolsForm(
    amps: amps ?? this.amps,
    feet: feet ?? this.feet,
    size: size ?? this.size,
    threePhase: threePhase ?? this.threePhase,
    voltage: voltage ?? this.voltage,
  );

  Map<String, dynamic> toJson() => {
    'amps': amps,
    'feet': feet,
    'size': size,
    'three': threePhase,
    'volts': voltage,
  };

  factory ToolsForm.fromJson(Map<String, dynamic> j) => ToolsForm(
    amps: (j['amps'] as num?)?.toDouble() ?? 20,
    feet: (j['feet'] as num?)?.toDouble() ?? 100,
    size: '${j['size'] ?? '12'}',
    threePhase: j['three'] == true,
    voltage: (j['volts'] as num?)?.toDouble() ?? 120,
  );
}

/// Root application state, persisted as one JSON document.
class AppState {
  const AppState({
    this.localeCode = 'system',
    this.themeCode = 'system',
    this.progress = const {},
    this.wrongIds = const [],
    this.mocks = const [],
    this.toolsForm = const ToolsForm(),
  });

  final String localeCode;
  final String themeCode;
  final Map<String, TopicProgress> progress;

  /// Error notebook: question ids answered wrongly and not yet re-answered
  /// correctly.
  final List<String> wrongIds;
  final List<MockResult> mocks;
  final ToolsForm toolsForm;

  AppState copyWith({
    String? localeCode,
    String? themeCode,
    Map<String, TopicProgress>? progress,
    List<String>? wrongIds,
    List<MockResult>? mocks,
    ToolsForm? toolsForm,
  }) => AppState(
    localeCode: localeCode ?? this.localeCode,
    themeCode: themeCode ?? this.themeCode,
    progress: progress ?? this.progress,
    wrongIds: wrongIds ?? this.wrongIds,
    mocks: mocks ?? this.mocks,
    toolsForm: toolsForm ?? this.toolsForm,
  );

  Map<String, dynamic> toJson() => {
    'schema': 1,
    'locale': localeCode,
    'theme': themeCode,
    'progress': progress.map((k, v) => MapEntry(k, v.toJson())),
    'wrong': wrongIds,
    'mocks': mocks.map((m) => m.toJson()).toList(),
    'tools': toolsForm.toJson(),
  };

  factory AppState.fromJson(Map<String, dynamic> j) => AppState(
    localeCode: (j['locale'] as String?) ?? 'system',
    themeCode: (j['theme'] as String?) ?? 'system',
    progress: ((j['progress'] as Map?) ?? const {}).map(
      (k, v) => MapEntry(
        '$k',
        TopicProgress.fromJson(Map<String, dynamic>.from(v as Map)),
      ),
    ),
    wrongIds: [for (final e in (j['wrong'] as List?) ?? const []) '$e'],
    mocks: ((j['mocks'] as List?) ?? const [])
        .map((e) => MockResult.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    toolsForm: j['tools'] == null
        ? const ToolsForm()
        : ToolsForm.fromJson(Map<String, dynamic>.from(j['tools'] as Map)),
  );
}

const _storageKey = 'app_state_v1';

/// Loads the persisted state before runApp.
Future<AppState> loadInitialState() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return const AppState();
    return AppState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (e) {
    debugPrint('State load failed, starting empty: $e');
    return const AppState();
  }
}

final initialStateProvider = Provider<AppState>(
  (ref) => throw UnimplementedError('initialStateProvider must be overridden'),
);

final appProvider = NotifierProvider<AppController, AppState>(
  AppController.new,
);

class AppController extends Notifier<AppState> {
  @override
  AppState build() => ref.read(initialStateProvider);

  Future<void> _persist(AppState s) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(s.toJson()));
    } catch (e) {
      debugPrint('State save failed: $e');
    }
  }

  void _set(AppState s) {
    state = s;
    _persist(s);
  }

  void setLocale(String code) => _set(state.copyWith(localeCode: code));
  void setTheme(String code) => _set(state.copyWith(themeCode: code));
  void setToolsForm(ToolsForm form) => _set(state.copyWith(toolsForm: form));

  /// Records one answered practice question: bumps topic counters and moves
  /// the id in or out of the error notebook.
  void recordAnswer(String topic, String questionId, bool correct) {
    final p = state.progress[topic] ?? const TopicProgress();
    final progress = Map<String, TopicProgress>.of(state.progress)
      ..[topic] = TopicProgress(
        answered: p.answered + 1,
        correct: p.correct + (correct ? 1 : 0),
      );
    final wrong = List<String>.of(state.wrongIds);
    if (correct) {
      wrong.remove(questionId);
    } else if (!wrong.contains(questionId)) {
      wrong.add(questionId);
    }
    _set(state.copyWith(progress: progress, wrongIds: wrong));
  }

  void recordMock(int total, int correct) => _set(
    state.copyWith(
      mocks: [
        MockResult(
          id: DateTime.now().microsecondsSinceEpoch.toRadixString(36),
          at: DateTime.now(),
          total: total,
          correct: correct,
        ),
        ...state.mocks,
      ],
    ),
  );

  void removeWrong(String id) => _set(
    state.copyWith(wrongIds: state.wrongIds.where((e) => e != id).toList()),
  );

  void resetProgress() =>
      _set(state.copyWith(progress: const {}, wrongIds: const []));
}
