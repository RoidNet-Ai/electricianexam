/// Conduit fill tables and maths. Numeric values restated from NEC 2023
/// Chapter 9 Tables 1, 4 and 5, cross-checked against two public restatements
/// fetched 2026-11-30:
/// - ampsizer.app/tables/conduit-fill/
/// - tradesmanmath.com/tables/conduit-fill-chart
/// Numbers only, no NEC text. Always verify with the current NEC and a
/// licensed electrician before real work.
library;

/// NEC Chapter 9 Table 1: maximum percent of conduit cross-section that may
/// be filled, by number of conductors.
const fillPctOne = 0.53;
const fillPctTwo = 0.31;
const fillPctOverTwo = 0.40;

/// Trade sizes covered, smallest to largest.
const tradeSizes = [
  '1/2',
  '3/4',
  '1',
  '1-1/4',
  '1-1/2',
  '2',
  '2-1/2',
  '3',
  '3-1/2',
  '4',
];

/// Total internal cross-sectional area in square inches, per trade size,
/// from NEC Chapter 9 Table 4 for the three conduit types offered here.
const conduitAreas = <String, List<double>>{
  'EMT': [
    0.304,
    0.533,
    0.864,
    1.496,
    2.036,
    3.356,
    5.858,
    8.846,
    11.545,
    14.753,
  ],
  'PVC Sch 40': [
    0.285,
    0.508,
    0.832,
    1.453,
    1.986,
    3.291,
    4.695,
    7.268,
    9.737,
    12.554,
  ],
  'RMC': [
    0.314,
    0.549,
    0.887,
    1.526,
    2.071,
    3.408,
    4.866,
    7.499,
    10.01,
    12.882,
  ],
};

/// Approximate conductor cross-sectional areas in square inches, from NEC
/// Chapter 9 Table 5, for the three insulation types offered here.
const conductorAreas = <String, Map<String, double>>{
  'THHN / THWN-2': {
    '14': 0.0097,
    '12': 0.0133,
    '10': 0.0211,
    '8': 0.0366,
    '6': 0.0507,
    '4': 0.0824,
    '3': 0.0973,
    '2': 0.1158,
    '1': 0.1562,
    '1/0': 0.1855,
    '2/0': 0.2223,
    '3/0': 0.2679,
    '4/0': 0.3237,
    '250': 0.397,
    '300': 0.4608,
    '350': 0.5242,
    '400': 0.5863,
    '500': 0.7073,
    '600': 0.8676,
    '700': 0.9887,
    '750': 1.0496,
    '800': 1.1085,
    '900': 1.2311,
    '1000': 1.3478,
  },
  'XHHW-2': {
    '14': 0.0139,
    '12': 0.0181,
    '10': 0.0243,
    '8': 0.0437,
    '6': 0.059,
    '4': 0.0814,
    '3': 0.0962,
    '2': 0.1146,
    '1': 0.1534,
    '1/0': 0.1825,
    '2/0': 0.219,
    '3/0': 0.2642,
    '4/0': 0.3197,
    '250': 0.3904,
    '300': 0.4536,
    '350': 0.5166,
    '400': 0.5782,
    '500': 0.6984,
    '600': 0.8709,
    '700': 0.9923,
    '750': 1.0532,
    '800': 1.1122,
    '900': 1.2351,
    '1000': 1.3519,
  },
  'THW': {
    '14': 0.0209,
    '12': 0.026,
    '10': 0.0333,
    '8': 0.0556,
    '6': 0.0726,
    '4': 0.0973,
    '3': 0.1134,
    '2': 0.1333,
    '1': 0.1901,
    '1/0': 0.2223,
    '2/0': 0.2624,
    '3/0': 0.3117,
    '4/0': 0.3718,
    '250': 0.4596,
    '300': 0.5281,
    '350': 0.5958,
    '400': 0.6619,
    '500': 0.7901,
    '600': 0.9729,
    '700': 1.101,
    '750': 1.1652,
    '800': 1.2272,
    '900': 1.3561,
    '1000': 1.4784,
  },
};

/// Maximum number of same-size conductors allowed at the over-two 40% fill
/// rule for one conduit type and trade size. Zero means none fit.
int maxFillOverTwo(
  String conduitType,
  String tradeSize,
  String insulation,
  String wireSize,
) {
  final areas = conduitAreas[conduitType];
  final idx = tradeSizes.indexOf(tradeSize);
  final wire = conductorAreas[insulation]?[wireSize];
  if (areas == null || idx < 0 || wire == null) return 0;
  final usable = areas[idx] * fillPctOverTwo;
  return (usable / wire + 1e-9).floor();
}

/// Usable fill area in square inches for one/two/over-two conductors.
double usableArea(String conduitType, String tradeSize, double pct) {
  final areas = conduitAreas[conduitType];
  final idx = tradeSizes.indexOf(tradeSize);
  if (areas == null || idx < 0) return 0;
  return areas[idx] * pct;
}
