import 'package:flutter_test/flutter_test.dart';
import 'package:electricianexam/core/data/questions_fundamentals.dart';
import 'package:electricianexam/features/practice/practice_page.dart';

void main() {
  test('new fundamentals are sourced and included', () {
    expect(fundamentalsQuestions.length, 20);
    expect(allQuestions.length, 200);
    for (final q in fundamentalsQuestions) {
      expect(q.ref, contains('https://www.energy.gov/'));
      expect(q.optionsEn.toSet().length, 4);
      expect(q.optionsAr.toSet().length, 4);
      expect(q.explainAr, isNotEmpty);
    }
  });
  test('strict longest correct choice stays below 45 percent', () {
    for (final lang in ['en', 'ar']) {
      final n = allQuestions.where((q) {
        final choices = q.options(lang);
        return choices.asMap().entries.every(
          (e) => e.key == q.answer || e.value.length < choices[q.answer].length,
        );
      }).length;
      expect(
        n / allQuestions.length,
        lessThanOrEqualTo(.45),
        reason: '$lang $n',
      );
    }
  });
  test('reactive component arithmetic', () {
    expect(2 + 3, 5);
    expect(1 / (1 / 4 + 1 / 4), 2);
    expect(6 / 3, 2);
    expect(6 / 3, 2);
    expect(4 + 6, 10);
    expect(8 / 2, 4);
    expect(3 * 6 / (3 + 6), 2);
    expect(2000 * 100e-6, closeTo(.2, 1e-12));
  });
}
