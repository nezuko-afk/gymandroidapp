import 'package:bulkup/core/clock.dart';
import 'package:bulkup/core/progress.dart';
import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('strength maths', () {
    test('Epley e1RM; a single is its own max', () {
      expect(e1rm(100, 1), 100);
      expect(e1rm(60, 10), closeTo(80, 0.001));
    });

    test('best e1RM per session day, oldest first; PR only when the latest beats all earlier', () {
      WorkSet w(String day, int reps, double kg) => WorkSet('1', 'Bench press', day, reps, kg);
      final s = strengthByExercise([
        w('2030-01-07', 10, 40),
        w('2030-01-07', 8, 45), // better set same day
        w('2030-01-14', 10, 45),
      ]).single;
      expect(s.points.map((p) => p.$1), ['2030-01-07', '2030-01-14']);
      expect(s.first, closeTo(45 * (1 + 8 / 30), 0.001));
      expect(s.latest, closeTo(60, 0.001));
      expect(s.isPr, isTrue);

      final flat = strengthByExercise([w('2030-01-07', 10, 45), w('2030-01-14', 10, 40)]).single;
      expect(flat.isPr, isFalse, reason: 'a lighter day is not a PR');
      expect(strengthByExercise([w('2030-01-07', 10, 45)]).single.isPr, isFalse, reason: 'first session is not a PR');
    });

    test('exercises are ordered by most recent use; zero-weight/rep sets are ignored', () {
      final out = strengthByExercise([
        const WorkSet('1', 'Squat', '2030-01-07', 5, 60),
        const WorkSet('2', 'Curl', '2030-01-14', 10, 12),
        const WorkSet('3', 'Plank', '2030-01-15', 0, 0),
      ]);
      expect(out.map((e) => e.name), ['Curl', 'Squat']);
    });
  });

  test('week summary averages only days that have food', () {
    final s = WeekSummary.from([(kcal: 2000, protein: 100), (kcal: 3000, protein: 140)], 3);
    expect(s.daysLogged, 2);
    expect(s.avgKcal, 2500);
    expect(s.avgProtein, 120);
    expect(s.workouts, 3);
    expect(WeekSummary.from([], 0).daysLogged, 0);
  });

  group('db queries', () {
    late AppDb db;
    late Repository repo;
    setUp(() {
      db = memoryDb();
      repo = Repository(db, FakeServer().api());
    });
    tearDown(() => db.close());

    Future<void> meal(String id, String date, double kcal, double protein, {bool deleted = false}) => db
        .into(db.mealLogs)
        .insert(
          MealLogsCompanion.insert(
            clientId: id,
            logDate: date,
            foodId: '1',
            foodName: 'Rice',
            grams: 100,
            kcal: kcal,
            protein: protein,
            carbs: 0,
            fat: 0,
            updatedAt: '2030-01-01 00:00:00',
            deleted: Value(deleted),
          ),
        );

    test('day totals sum per day, skip deleted rows and respect the range', () async {
      await meal('a', '2030-01-07', 1000, 40);
      await meal('b', '2030-01-07', 500, 20);
      await meal('c', '2030-01-08', 700, 30);
      await meal('d', '2030-01-08', 9999, 99, deleted: true);
      await meal('e', '2030-02-01', 800, 50);
      final days = await db.watchDayTotals('2030-01-07', '2030-01-13').first;
      expect(days.map((d) => d.kcal).toList()..sort(), [700, 1500]);
    });

    test('only finished sessions in range count as workouts, and warm-ups are not working sets', () async {
      final ex = Exercise(id: '11', name: 'Hammer curl', muscleGroup: 'biceps', equipment: 'dumbbell');
      final done = await repo.startSession();
      await repo.addSet(sessionClientId: done, exercise: ex, reps: 10, weightKg: 5, setType: 'warmup');
      await repo.addSet(sessionClientId: done, exercise: ex, reps: 10, weightKg: 12.5);
      await repo.finishSession(done);
      await repo.startSession(); // left open: must not count

      final today = Ist.date(Ist.now());
      expect(await db.watchWorkoutCount(today, today).first, 1);
      expect(await db.watchWorkoutCount('2000-01-01', '2000-01-02').first, 0);
      final sets = await db.watchWorkSets().first;
      expect(sets.single.weightKg, 12.5);
      expect(sets.single.day, today);
    });
  });
}
