import 'dart:math';

/// Appetite Engine v1: plain rules that help someone who "isn't hungry" still hit their calories.
/// Pure Dart (no Flutter, no database) so it is easy to test.

typedef AUnit = ({String unit, double grams});

/// A food the engine may suggest, reduced to what it needs.
typedef AFood = ({String id, String name, bool liquid, double kcal100, List<AUnit> units});

/// One suggestion: a concrete portion of one food.
class Pick {
  final String foodId, name, unit;
  final double qty, grams, kcal;
  final bool liquid;
  const Pick({
    required this.foodId,
    required this.name,
    required this.unit,
    required this.qty,
    required this.grams,
    required this.kcal,
    required this.liquid,
  });
}

/// Never suggested as an "add-on", even though they are dense.
final _skip = RegExp(r'sugar|oil|jaggery|honey', caseSensitive: false);

const _minKcal = 80.0; // below this a suggestion is not worth the effort
const _goalKcal = 180.0; // the size of add-on we aim for
const _maxQty = 3;

/// The most sensible portion of [f] for a gap of [left] kcal: close to [_goalKcal], small counts preferred.
/// Null if no portion fits.
Pick? portionFor(AFood f, double left) {
  Pick? best;
  var bestScore = -double.infinity;
  for (final u in f.units) {
    for (var q = 1; q <= _maxQty; q++) {
      final grams = u.grams * q;
      final kcal = f.kcal100 * grams / 100;
      if (kcal < _minKcal || kcal > left) continue;
      final score = -(kcal - _goalKcal).abs() - 25.0 * (q - 1);
      if (score > bestScore) {
        bestScore = score;
        best = Pick(
          foodId: f.id,
          name: f.name,
          unit: u.unit,
          qty: q.toDouble(),
          grams: grams,
          kcal: kcal,
          liquid: f.liquid,
        );
      }
    }
  }
  return best;
}

/// Up to [max] suggestions to close a gap of [left] kcal.
///
/// Hunger 1–2 ("not hungry") leads with drinks, because liquid calories go down easier;
/// otherwise dense add-ons lead and one drink follows. Foods already eaten today come last.
List<Pick> suggest({
  required List<AFood> foods,
  required double left,
  int? hunger,
  Set<String> loggedToday = const {},
  int max = 3,
}) {
  if (left < _minKcal) return const [];
  final picks = <Pick>[];
  for (final f in foods) {
    if (_skip.hasMatch(f.name)) continue;
    final p = portionFor(f, left);
    if (p != null) picks.add(p);
  }
  int rank(Pick a, Pick b) {
    final fresh = (loggedToday.contains(a.foodId) ? 1 : 0).compareTo(loggedToday.contains(b.foodId) ? 1 : 0);
    if (fresh != 0) return fresh;
    final near = (a.kcal - _goalKcal).abs().compareTo((b.kcal - _goalKcal).abs());
    return near != 0 ? near : a.name.compareTo(b.name);
  }

  final drinks = picks.where((p) => p.liquid).toList()..sort(rank);
  final dense = picks.where((p) => !p.liquid).toList()..sort(rank);
  final notHungry = hunger != null && hunger <= 2;
  final out = notHungry
      ? [...drinks.take(2), ...dense.take(1), ...drinks.skip(2), ...dense.skip(1)]
      : [...dense.take(2), ...drinks.take(1), ...dense.skip(2), ...drinks.skip(1)];
  return out.take(max).toList();
}

/// How to spread what is left over the rest of the day.
class PlateSplit {
  /// Plates (meals/snacks) to eat, and kcal for each, rounded to 10.
  final int plates, perPlate;

  /// Plates beyond the meals still ahead: small extra snacks between them.
  final int extra;
  const PlateSplit(this.plates, this.perPlate, this.extra);
}

/// Splits [left] kcal over [slotsLeft] meals still ahead. If that would make plates bigger than
/// [comfortable] (what the person usually manages in one go), adds small extra plates instead.
PlateSplit plateSplit({required double left, required int slotsLeft, double comfortable = 600}) {
  final ahead = max(slotsLeft, 1);
  var plates = ahead;
  if (left / plates > comfortable) plates = (left / comfortable).ceil();
  final per = (left / plates / 10).round() * 10;
  return PlateSplit(plates, per, plates - slotsLeft > 0 ? plates - slotsLeft : 0);
}

/// "Comfortable" meal size from the person's own history: the usual per-meal kcal, a bit above,
/// kept within a sane range. Null/empty history gives 600.
double comfortableMeal(List<double> pastMealKcal) {
  if (pastMealKcal.length < 3) return 600;
  final avg = pastMealKcal.reduce((a, b) => a + b) / pastMealKcal.length;
  return (avg * 1.15).clamp(400, 800).toDouble();
}
