// Pure progress maths (no Flutter, no db) so it is easy to test.

/// Epley estimated one-rep max. A single is its own max.
double e1rm(double weightKg, int reps) => reps <= 1 ? weightKg : weightKg * (1 + reps / 30);

/// One working (non-warm-up) set, with the IST day of its session.
class WorkSet {
  final String exerciseId, exerciseName, day;
  final int reps;
  final double weightKg;
  const WorkSet(this.exerciseId, this.exerciseName, this.day, this.reps, this.weightKg);
}

/// Best estimated 1RM per session day for one exercise, oldest first.
class Strength {
  final String exerciseId, name;
  final List<(String day, double e1rm)> points;
  const Strength(this.exerciseId, this.name, this.points);

  double get best => points.map((p) => p.$2).reduce((a, b) => a > b ? a : b);
  double get latest => points.last.$2;
  double get first => points.first.$2;

  /// The latest session set a new best (needs at least two sessions to mean anything).
  bool get isPr =>
      points.length >= 2 &&
      latest >= best &&
      latest > points.take(points.length - 1).map((p) => p.$2).reduce((a, b) => a > b ? a : b);
}

/// Groups sets by exercise and session day. Exercises are ordered by most recent use.
List<Strength> strengthByExercise(Iterable<WorkSet> sets) {
  final byEx = <String, Map<String, double>>{};
  final names = <String, String>{};
  for (final s in sets) {
    if (s.reps <= 0 || s.weightKg <= 0) continue;
    names[s.exerciseId] = s.exerciseName;
    final days = byEx.putIfAbsent(s.exerciseId, () => {});
    final v = e1rm(s.weightKg, s.reps);
    if (v > (days[s.day] ?? 0)) days[s.day] = v;
  }
  final out = <Strength>[];
  byEx.forEach((id, days) {
    final keys = days.keys.toList()..sort();
    out.add(Strength(id, names[id]!, [for (final k in keys) (k, days[k]!)]));
  });
  out.sort((a, b) => b.points.last.$1.compareTo(a.points.last.$1));
  return out;
}

/// Last-7-days picture: how close eating and training were to plan.
class WeekSummary {
  final int daysLogged, workouts;
  final double avgKcal, avgProtein;
  const WeekSummary({
    required this.daysLogged,
    required this.workouts,
    required this.avgKcal,
    required this.avgProtein,
  });

  /// Average over the days that have any food logged (an empty day is "not logged", not "0 kcal").
  factory WeekSummary.from(List<({double kcal, double protein})> days, int workouts) {
    if (days.isEmpty) return WeekSummary(daysLogged: 0, workouts: workouts, avgKcal: 0, avgProtein: 0);
    return WeekSummary(
      daysLogged: days.length,
      workouts: workouts,
      avgKcal: days.fold(0.0, (a, d) => a + d.kcal) / days.length,
      avgProtein: days.fold(0.0, (a, d) => a + d.protein) / days.length,
    );
  }
}
