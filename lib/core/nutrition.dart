/// Pure nutrition maths, mirrored from the backend so the Today screen
/// stays correct while offline. The server recomputes on /sync and wins.
class Macros {
  final double kcal, protein, carbs, fat;
  const Macros({this.kcal = 0, this.protein = 0, this.carbs = 0, this.fat = 0});
  static const zero = Macros();

  Macros operator +(Macros o) =>
      Macros(kcal: kcal + o.kcal, protein: protein + o.protein, carbs: carbs + o.carbs, fat: fat + o.fat);

  /// Macros for [grams] of a food given its per-100 g values, rounded to 0.1.
  static Macros forGrams({
    required double grams,
    required double kcal100,
    required double protein100,
    required double carbs100,
    required double fat100,
  }) {
    double r(double per100) => (per100 * grams / 100 * 10).roundToDouble() / 10;
    return Macros(kcal: r(kcal100), protein: r(protein100), carbs: r(carbs100), fat: r(fat100));
  }
}

class Targets {
  final int kcal, protein, carbs, fat;
  const Targets({required this.kcal, required this.protein, required this.carbs, required this.fat});

  factory Targets.fromJson(Map<String, dynamic> j) => Targets(
    kcal: asInt(j['kcal']),
    protein: asInt(j['protein_g']),
    carbs: asInt(j['carbs_g']),
    fat: asInt(j['fat_g']),
  );

  Map<String, dynamic> toJson() => {'kcal': kcal, 'protein_g': protein, 'carbs_g': carbs, 'fat_g': fat};
}

/// Catalyst returns numbers as strings ("264.00") – accept either.
double asDouble(Object? v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int asInt(Object? v) => v is num ? v.round() : (double.tryParse('${v ?? ''}') ?? 0).round();
bool asBool(Object? v) => v == true || v == 'true';
String? asIdOrNull(Object? v) => (v == null || '$v'.isEmpty) ? null : '$v';

/// Formats grams/units for display: 1 → "1", 1.5 → "1.5".
String trimNum(num v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

/// "1 item" / "2 items".
String countLabel(int n, String one, [String? many]) => '$n ${n == 1 ? one : (many ?? '${one}s')}';

/// Unit name agreeing with the quantity: 1 cube, 2 cubes, 1.5 katoris, 3 tbsp.
String unitFor(num qty, String unit) {
  const invariant = {'g', 'kg', 'ml', 'l', 'tbsp', 'tsp', 'oz'};
  if (qty == 1 || invariant.contains(unit) || unit.isEmpty) return unit;
  if (RegExp(r'(s|sh|ch|x)$').hasMatch(unit)) return '${unit}es';
  return '${unit}s';
}
