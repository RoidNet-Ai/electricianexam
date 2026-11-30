import 'package:electricianexam/core/exam/exam.dart';
import 'package:electricianexam/features/practice/practice_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('question bank integrity', () {
    test('every topic has at least 10 questions', () {
      for (final t in topics) {
        expect(
          byTopic(t).length,
          greaterThanOrEqualTo(10),
          reason: 'topic $t is thin',
        );
      }
    });

    test('ids are unique', () {
      final ids = allQuestions.map((q) => q.id).toSet();
      expect(ids.length, allQuestions.length);
    });

    test('every question has 4 options, a valid answer and a reference', () {
      for (final q in allQuestions) {
        expect(q.optionsEn.length, 4, reason: q.id);
        expect(q.optionsAr.length, 4, reason: q.id);
        expect(q.answer, inInclusiveRange(0, 3), reason: q.id);
        expect(q.ref, isNotEmpty, reason: q.id);
        expect(q.stemEn, isNotEmpty, reason: q.id);
        expect(q.stemAr, isNotEmpty, reason: q.id);
        expect(q.explainEn, isNotEmpty, reason: q.id);
        expect(q.explainAr, isNotEmpty, reason: q.id);
        expect(topics, contains(q.topic), reason: q.id);
      }
    });

    test('no duplicate stems and no near-identical options within a question', () {
      final stems = allQuestions.map((q) => q.stemEn.toLowerCase()).toSet();
      expect(stems.length, allQuestions.length);
      for (final q in allQuestions) {
        final opts = q.optionsEn.map((o) => o.toLowerCase().trim()).toSet();
        expect(opts.length, 4, reason: '${q.id} has duplicate options');
      }
    });

    test('all-correct answer position varies (no key pattern)', () {
      final counts = <int, int>{};
      for (final q in allQuestions) {
        counts[q.answer] = (counts[q.answer] ?? 0) + 1;
      }
      // No position should hold more than 45% of the bank.
      for (final e in counts.entries) {
        expect(
          e.value / allQuestions.length,
          lessThan(0.45),
          reason: 'answer position ${e.key} is overused',
        );
      }
    });
  });

  group('scoring', () {
    test('scoreSession counts and buckets per topic', () {
      final qs = byTopic('protection').take(2).toList();
      final r = scoreSession(qs, [
        AnswerRecord(questionId: qs[0].id, correct: true),
        AnswerRecord(questionId: qs[1].id, correct: false),
      ]);
      expect(r.total, 2);
      expect(r.correct, 1);
      expect(r.pct, 50);
      expect(r.byTopic['protection'], [true, false]);
    });

    test('mockPassed uses the 70% threshold', () {
      expect(mockPassed(69.9), false);
      expect(mockPassed(70), true);
    });
  });

  group('tools math (machine-verified)', () {
    test('Table 310.16 spot values (75 C copper)', () {
      expect(ampacityCu75['14'], 20);
      expect(ampacityCu75['12'], 25);
      expect(ampacityCu75['10'], 35);
      expect(ampacityCu75['6'], 65);
      expect(ampacityCu75['4/0'], 230);
    });

    test('small-conductor rule: min size picker respects 75 C column', () {
      expect(minCopperSize75(19 * 1.25), '10'); // 23.75 A -> 10 AWG (35 A)
      expect(minCopperSize75(20), '12');
      expect(minCopperSize75(40), '8');
    });

    test('nextStandardBreaker rounds to 240.6(A) values', () {
      expect(nextStandardBreaker(19 * 1.25), 25);
      expect(nextStandardBreaker(40), 40);
      expect(nextStandardBreaker(41), 45);
      expect(nextStandardBreaker(801), isNull);
    });

    test('voltage drop matches hand computation', () {
      // 20 A, 100 ft one-way, 12 AWG Cu (CM 6530), single phase:
      // VD = 2 * 12.9 * 100 * 20 / 6530 = 7.90 V
      final vd = voltageDropSinglePhase(
        amps: 20,
        oneWayFeet: 100,
        size: '12',
      );
      expect(vd, closeTo(7.902, 0.01));
      // 7.90 V on 120 V = 6.6% -> over the 3% recommendation.
      expect(vd / 120 * 100, greaterThan(3));
    });

    test('three-phase drop is lower by sqrt(3) vs 2', () {
      final vd3 = voltageDropThreePhase(amps: 20, oneWayFeet: 100, size: '12');
      expect(vd3, closeTo(7.902 * 1.7320508 / 2, 0.01));
    });

    test('dwelling demand per Table 220.45', () {
      // 10500 VA: 3000 + 7500 * 0.35 = 5625
      expect(dwellingDemandVA(10500), closeTo(5625, 0.001));
      expect(dwellingDemandVA(2000), 2000);
    });

    test('lighting load is 3 VA per sq ft', () {
      expect(dwellingLightingVA(2000), 6000);
    });
  });

  group('aptitude answers (machine-verified)', () {
    String correct(String id) {
      final q = allQuestions.firstWhere((q) => q.id == id);
      return q.optionsEn[q.answer];
    }

    test('arithmetic items', () {
      expect(correct('a01'), contains('177')); // 500 - 175 - 148
      expect(correct('a02'), contains('0.375')); // 3/8
      expect(correct('a03'), contains('4800')); // 240 * 20
      expect(correct('a04'), contains('6')); // (25 - 7) / 3
      expect(correct('a05'), contains('135')); // 18 * 7.5
      expect(correct('a08'), contains('25')); // 10 + 15 series
      expect(correct('a09'), contains('12')); // 120 / 10
      expect(correct('a10'), contains('36')); // 0.15 * 240
      expect(correct('a11'), contains('1/4')); // 3/4 - 1/2
      expect(correct('a12'), contains('5')); // ceil(47 / 10)
      expect(correct('a14'), contains('48')); // 12 * 4
      expect(correct('a18'), contains('84')); // 336 / 4
      expect(correct('a19'), contains('13')); // sqrt(12^2 + 5^2)
    });

    test('series items', () {
      expect(correct('a06'), contains('36')); // squares
      expect(correct('a07'), contains('48')); // doubling
      expect(correct('a13'), contains('1')); // divide by 3
    });
  });
}
