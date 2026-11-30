import 'package:electricianexam/core/data/questions_fundamentals.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:electricianexam/core/data/questions_protection.dart';
import 'package:electricianexam/core/data/questions_methods.dart';
import 'package:electricianexam/core/data/questions_grounding_loads.dart';
import 'package:electricianexam/core/data/questions_motors_theory.dart';
import 'package:electricianexam/core/data/questions_aptitude.dart';
import 'package:electricianexam/core/exam/answer_layout.dart';
import 'package:electricianexam/features/practice/practice_page.dart';

void main() {
  final rawBank = [
    ...protectionQuestions,
    ...methodsQuestions,
    ...groundingQuestions,
    ...loadsQuestions,
    ...motorsQuestions,
    ...theoryQuestions,
    ...aptitudeQuestions,
    ...fundamentalsQuestions,
  ];

  test('layout keeps the correct option correct and lists aligned', () {
    expect(allQuestions.length, rawBank.length);
    for (var i = 0; i < rawBank.length; i++) {
      final q = rawBank[i];
      final laid = allQuestions[i];
      expect(laid.id, q.id);
      expect(
        laid.optionsEn[laid.answer],
        q.optionsEn[q.answer],
        reason: '${q.id} en',
      );
      expect(
        laid.optionsAr[laid.answer],
        q.optionsAr[q.answer],
        reason: '${q.id} ar',
      );
      for (var c = 0; c < q.optionsEn.length; c++) {
        final j = laid.optionsEn.indexOf(q.optionsEn[c]);
        expect(j, isNonNegative, reason: '${q.id} option $c');
        expect(laid.optionsAr[j], q.optionsAr[c], reason: '${q.id} ar $c');
        if (isLockedChoice(q.optionsEn[c])) {
          expect(laid.optionsEn[c], q.optionsEn[c], reason: 'locked ${q.id}');
        }
      }
    }
  });

  test('correct-answer slots are evenly distributed', () {
    final counts = <int, int>{};
    for (final q in allQuestions) {
      counts[q.answer] = (counts[q.answer] ?? 0) + 1;
    }
    final expected = allQuestions.length / 4;
    for (var slot = 0; slot < 4; slot++) {
      final c = counts[slot] ?? 0;
      expect(c, greaterThan(expected * 0.5), reason: 'slot $slot: $counts');
      expect(c, lessThan(expected * 1.5 + 2), reason: 'slot $slot: $counts');
    }
  });
}
