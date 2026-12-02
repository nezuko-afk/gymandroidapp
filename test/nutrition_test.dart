import 'package:bulkup/core/clock.dart';
import 'package:bulkup/core/nutrition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('macros scale per 100 g and round to 0.1', () {
    final m = Macros.forGrams(grams: 150, kcal100: 116, protein100: 6.8, carbs100: 18, fat100: 1.2);
    expect(m.kcal, 174.0);
    expect(m.protein, 10.2);
    expect(m.carbs, 27.0);
    expect(m.fat, 1.8);
  });

  test('Catalyst string numbers parse', () {
    expect(asDouble('264.00'), 264.0);
    expect(asInt('2730'), 2730);
    expect(asBool('true'), isTrue);
    expect(asBool('false'), isFalse);
    expect(asIdOrNull(''), isNull);
    final t = Targets.fromJson({'kcal': '2730', 'protein_g': 128, 'carbs_g': '384.00', 'fat_g': '76'});
    expect([t.kcal, t.protein, t.carbs, t.fat], [2730, 128, 384, 76]);
  });

  test('IST clock and week start', () {
    // 2026-12-02 20:00 UTC is 2026-12-03 01:30 IST (a Thursday).
    final at = DateTime.utc(2026, 12, 2, 20);
    expect(Ist.today(at), '2026-12-03');
    expect(Ist.stamp(at), '2026-12-03 01:30:00');
    expect(Ist.date(Ist.weekStart(Ist.now(at))), '2026-11-30');
    expect(Ist.hhmmToMinutes('13:30'), 810);
  });

  test('trimNum', () {
    expect(trimNum(1), '1');
    expect(trimNum(1.5), '1.5');
    expect(trimNum(150.0), '150');
  });
}
