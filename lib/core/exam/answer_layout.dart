/// Deterministic answer layout: evens out the correct-answer slot across
/// the bank. The English and Arabic option lists are permuted together;
/// "all of the above"-style options keep their authored slot.
library;

import 'exam.dart';

/// True for options that must keep their position, like
/// "All of the above" or "None of the above".
bool isLockedChoice(String text) {
  final s = text.trim().toLowerCase();
  const needles = [
    'all of the above',
    'none of the above',
    'both of the above',
    'كل ما سبق',
    'جميع ما سبق',
    'لا شيء مما سبق',
  ];
  return needles.any(s.contains);
}

extension AnswerLayout on Question {
  /// Correct option moves to slot `position % options.length` (wrapping
  /// past locked slots); wrong options keep their authored order.
  /// Deterministic per [position]: even slot distribution by construction.
  Question laidOut(int position) {
    final n = optionsEn.length;
    if (n < 2 || isLockedChoice(optionsEn[answer])) return this;
    var target = position % n;
    var guard = 0;
    while (isLockedChoice(optionsEn[target]) && guard < n) {
      target = (target + 1) % n;
      guard++;
    }
    if (target == answer) return this;
    final en = List<String>.of(optionsEn);
    final ar = List<String>.of(optionsAr);
    final te = en[target];
    en[target] = en[answer];
    en[answer] = te;
    final ta = ar[target];
    ar[target] = ar[answer];
    ar[answer] = ta;
    return Question(
      id: id,
      topic: topic,
      stemEn: stemEn,
      stemAr: stemAr,
      optionsEn: en,
      optionsAr: ar,
      answer: target,
      explainEn: explainEn,
      explainAr: explainAr,
      ref: ref,
    );
  }
}
