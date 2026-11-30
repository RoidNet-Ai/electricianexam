/// Exam domain: question model, quiz sessions, scoring, and the electrical
/// calculation tools. Pure Dart, unit-tested.
library;

/// One practice question. All questions are original text written for this
/// app; [ref] names the NEC 2023 article the concept comes from (the NEC
/// itself is copyrighted NFPA text and is never reproduced).
class Question {
  const Question({
    required this.id,
    required this.topic,
    required this.stemEn,
    required this.stemAr,
    required this.optionsEn,
    required this.optionsAr,
    required this.answer,
    required this.explainEn,
    required this.explainAr,
    required this.ref,
  });

  final String id;

  /// Topic key, one of [topics].
  final String topic;
  final String stemEn;
  final String stemAr;

  /// Exactly four options.
  final List<String> optionsEn;
  final List<String> optionsAr;

  /// Index into options, 0-3.
  final int answer;
  final String explainEn;
  final String explainAr;

  /// NEC 2023 reference, e.g. 'NEC 210.8(A)'.
  final String ref;

  String stem(String code) => code == 'ar' ? stemAr : stemEn;
  List<String> options(String code) => code == 'ar' ? optionsAr : optionsEn;
  String explain(String code) => code == 'ar' ? explainAr : explainEn;
}

/// The six bank topics.
const topics = <String>[
  'protection', // overcurrent, GFCI, AFCI, breakers - NEC 210, 240
  'methods', // wiring methods, ampacity, boxes - NEC 300-398, 310, 314
  'grounding', // grounding and bonding - NEC 250
  'loads', // load calculations and services - NEC 220, 230
  'motors', // motors and HVAC - NEC 430, 440
  'theory', // electrical theory, voltage drop, special locations
  'aptitude', // apprenticeship aptitude: math, series, reading
];

/// One answered question inside a session.
class AnswerRecord {
  const AnswerRecord({required this.questionId, required this.correct});
  final String questionId;
  final bool correct;

  Map<String, dynamic> toJson() => {'q': questionId, 'c': correct};
  factory AnswerRecord.fromJson(Map<String, dynamic> j) =>
      AnswerRecord(questionId: '${j['q']}', correct: j['c'] == true);
}

/// Scores a finished session.
({int total, int correct, double pct, Map<String, List<bool>> byTopic})
scoreSession(List<Question> asked, List<AnswerRecord> answers) {
  final byId = {for (final q in asked) q.id: q};
  var correct = 0;
  final byTopic = <String, List<bool>>{};
  for (final a in answers) {
    final q = byId[a.questionId];
    if (q == null) continue;
    if (a.correct) correct++;
    (byTopic[q.topic] ??= []).add(a.correct);
  }
  final total = answers.length;
  return (
    total: total,
    correct: correct,
    pct: total == 0 ? 0 : correct / total * 100,
    byTopic: byTopic,
  );
}

/// A mock exam passes at 70%, the common journeyman threshold.
bool mockPassed(double pct) => pct >= 70;

// ---------------------------------------------------------------------------
// Electrical calculation tools
// ---------------------------------------------------------------------------

/// Conductor ampacities from NEC Table 310.16, copper, in free air / raceway,
/// the columns an exam actually uses. Verified against published copies of
/// the table 2026-11-28 (cerrowire.com/ampacity-charts mirrors 310.16).
const ampacityCu75 = <String, int>{
  '14': 20,
  '12': 25,
  '10': 35,
  '8': 50,
  '6': 65,
  '4': 85,
  '3': 100,
  '2': 115,
  '1': 130,
  '1/0': 150,
  '2/0': 175,
  '3/0': 200,
  '4/0': 230,
  '250': 255,
  '300': 285,
  '350': 310,
  '400': 335,
  '500': 380,
};

const ampacityCu90 = <String, int>{
  '14': 25,
  '12': 30,
  '10': 40,
  '8': 55,
  '6': 75,
  '4': 95,
  '3': 115,
  '2': 130,
  '1': 145,
  '1/0': 170,
  '2/0': 195,
  '3/0': 225,
  '4/0': 260,
  '250': 290,
  '300': 320,
  '350': 350,
  '400': 380,
  '500': 430,
};

/// Standard overcurrent device ratings, NEC 240.6(A).
const standardBreakerAmps = <int>[
  15,
  20,
  25,
  30,
  35,
  40,
  45,
  50,
  60,
  70,
  80,
  90,
  100,
  110,
  125,
  150,
  175,
  200,
  225,
  250,
  300,
  350,
  400,
  450,
  500,
  600,
  700,
  800,
];

/// Next standard rating at or above [amps] (the 240.4(B) round-up rule, where
/// permitted). Returns null when above 800 A.
int? nextStandardBreaker(double amps) {
  for (final b in standardBreakerAmps) {
    if (b >= amps) return b;
  }
  return null;
}

/// The 240.4(D) small-conductor overcurrent caps.
const smallConductorCap = <String, int>{'14': 15, '12': 20, '10': 30};

/// Smallest copper size (75 C column) whose ampacity covers [amps], applying
/// the 240.4(D) small-conductor caps so 14/12/10 AWG are never picked beyond
/// 15/20/30 A of protection.
String? minCopperSize75(double amps) {
  for (final e in ampacityCu75.entries) {
    final cap = smallConductorCap[e.key];
    if (cap != null) {
      if (cap >= amps) return e.key;
      continue;
    }
    if (e.value >= amps) return e.key;
  }
  return null;
}

/// Circular-mil areas used by the voltage-drop formula.
const cmilOf = <String, int>{
  '14': 4110,
  '12': 6530,
  '10': 10380,
  '8': 16510,
  '6': 26240,
  '4': 41740,
  '3': 52620,
  '2': 66360,
  '1': 83690,
  '1/0': 105600,
  '2/0': 133100,
  '3/0': 167800,
  '4/0': 211600,
  '250': 250000,
  '300': 300000,
  '350': 350000,
  '400': 400000,
  '500': 500000,
};

/// Single-phase voltage drop in volts: VD = 2 * K * L * I / CM, with K = 12.9
/// for copper at 75 C. The NEC recommends (210.19(A) Informational Note,
/// 215.2(A) Informational Note) max 3% on a branch circuit, 5% total.
double voltageDropSinglePhase({
  required double amps,
  required double oneWayFeet,
  required String size,
}) {
  final cm = cmilOf[size];
  if (cm == null || cm == 0) return double.nan;
  return 2 * 12.9 * oneWayFeet * amps / cm;
}

/// Three-phase voltage drop: sqrt(3) * K * L * I / CM.
double voltageDropThreePhase({
  required double amps,
  required double oneWayFeet,
  required String size,
}) {
  final cm = cmilOf[size];
  if (cm == null || cm == 0) return double.nan;
  return 1.7320508075688772 * 12.9 * oneWayFeet * amps / cm;
}

/// General lighting demand for a dwelling, NEC Table 220.12: 3 VA per
/// square foot. Returns VA.
double dwellingLightingVA(double squareFeet) => squareFeet * 3;

/// Dwelling demand factor per NEC Table 220.45 (2023 numbering): first
/// 3000 VA at 100%, 3001-120000 at 35%, remainder at 25%.
double dwellingDemandVA(double totalVA) {
  if (totalVA <= 3000) return totalVA;
  if (totalVA <= 120000) return 3000 + (totalVA - 3000) * 0.35;
  return 3000 + 117000 * 0.35 + (totalVA - 120000) * 0.25;
}
