import 'package:flutter_test/flutter_test.dart';
import 'package:electricianexam/core/data/conduit_fill.dart';

void main() {
  test('fill percentages restate NEC Ch.9 Table 1', () {
    expect(fillPctOne, 0.53);
    expect(fillPctTwo, 0.31);
    expect(fillPctOverTwo, 0.40);
  });

  test('12 AWG THHN in 3/4 EMT: 16 conductors (matches published chart)', () {
    // 0.533 in2 x 40% = 0.2132; 0.2132 / 0.0133 = 16.03 -> 16.
    expect(maxFillOverTwo('EMT', '3/4', 'THHN / THWN-2', '12'), 16);
  });

  test('14 AWG THHN in 1/2 EMT: 12 conductors', () {
    // 0.304 x 0.40 = 0.1216; 0.1216 / 0.0097 = 12.54 -> 12.
    expect(maxFillOverTwo('EMT', '1/2', 'THHN / THWN-2', '14'), 12);
  });

  test('PVC Sch 40 is smaller than EMT at 1/2 in', () {
    expect(
      maxFillOverTwo('PVC Sch 40', '1/2', 'THHN / THWN-2', '14'),
      lessThan(maxFillOverTwo('EMT', '1/2', 'THHN / THWN-2', '14')),
    );
  });

  test('usable area honors the fill percent', () {
    expect(usableArea('EMT', '1/2', fillPctOverTwo), closeTo(0.1216, 1e-6));
    expect(usableArea('EMT', '1/2', fillPctOne), closeTo(0.16112, 1e-6));
  });
}
