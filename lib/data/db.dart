import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/progress.dart';

import 'package:drift_flutter/drift_flutter.dart';

part 'db.g.dart';

/// Foods seen via search, cached so search and logging work offline.
class Foods extends Table {
  TextColumn get id => text()(); // server ROWID
  TextColumn get name => text()();
  TextColumn get nameLocal => text().nullable()();
  TextColumn get category => text().nullable()();
  RealColumn get kcal100 => real()();
  RealColumn get protein100 => real()();
  RealColumn get carbs100 => real()();
  RealColumn get fat100 => real()();
  BoolColumn get isDense => boolean().withDefault(const Constant(false))();
  BoolColumn get isLiquid => boolean().withDefault(const Constant(false))();

  /// JSON list of {"unit": "katori", "grams": 150}.
  TextColumn get unitsJson => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}

class Slots extends Table {
  TextColumn get id => text()(); // server ROWID
  TextColumn get name => text()();
  TextColumn get timeHhmm => text()();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The offline-first log. Rows are written here first; `dirty` rows are
/// pushed by SyncService and cleared once the server has them.
class MealLogs extends Table {
  TextColumn get clientId => text()(); // UUID v4
  TextColumn get logDate => text()(); // YYYY-MM-DD (IST)
  TextColumn get slotId => text().nullable()();
  TextColumn get foodId => text()();
  TextColumn get foodName => text()();
  TextColumn get unit => text().nullable()();
  RealColumn get qty => real().nullable()();
  RealColumn get grams => real()();
  RealColumn get kcal => real()();
  RealColumn get protein => real()();
  RealColumn get carbs => real()();
  RealColumn get fat => real()();
  TextColumn get updatedAt => text()(); // YYYY-MM-DD HH:mm:ss (IST)
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  TextColumn get syncError => text().nullable()();

  @override
  Set<Column> get primaryKey => {clientId};
}

/// The exercise catalogue, cached from GET /exercises.
class Exercises extends Table {
  TextColumn get id => text()(); // server ROWID
  TextColumn get name => text()();
  TextColumn get muscleGroup => text().withDefault(const Constant(''))();
  TextColumn get equipment => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A gym session. `endedAt` is null while it is in progress.
/// `rev` bumps on every local write so sync only clears what it sent.
class WorkoutSessions extends Table {
  TextColumn get clientId => text()();
  TextColumn get startedAt => text()(); // YYYY-MM-DD HH:mm:ss (IST)
  TextColumn get endedAt => text().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get rev => integer().withDefault(const Constant(0))();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {clientId};
}

class WorkoutSets extends Table {
  TextColumn get clientId => text()();
  TextColumn get sessionClientId => text()();
  TextColumn get exerciseId => text()();
  TextColumn get exerciseName => text()();
  IntColumn get setNo => integer()();
  IntColumn get reps => integer()();
  RealColumn get weightKg => real()();
  TextColumn get setType => text().withDefault(const Constant('normal'))();

  /// Logging order within the session (microseconds since epoch).
  IntColumn get seq => integer()();
  IntColumn get rev => integer().withDefault(const Constant(0))();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  TextColumn get syncError => text().nullable()();

  @override
  Set<Column> get primaryKey => {clientId};
}

/// One row of the workout history list.
class SessionSummary {
  final String clientId, startedAt;
  final String? endedAt;
  final int sets;
  final double volumeKg;
  final List<String> exercises;
  const SessionSummary({
    required this.clientId,
    required this.startedAt,
    required this.endedAt,
    required this.sets,
    required this.volumeKg,
    required this.exercises,
  });
}

/// A saved meal ("my usual breakfast"). Items are a JSON list of entries
/// (food_id, food_name, unit, qty, grams, kcal, protein, carbs, fat). Kept on the phone.
class MealTemplates extends Table {
  TextColumn get id => text()(); // UUID v4
  TextColumn get name => text()();
  TextColumn get itemsJson => text()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One weigh-in per week (week_start is the Monday, IST).
class Checkins extends Table {
  TextColumn get clientId => text()();
  TextColumn get weekStart => text()();
  RealColumn get weightKg => real()();
  RealColumn get waistCm => real().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get rev => integer().withDefault(const Constant(0))();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  /// 'front' | 'vein_forearm'. The picture itself is a file on the phone (`photoPath`) until it is
  /// uploaded; then `photoKey` is its place in the cloud bucket. `photoState`: none | pending | uploaded.
  TextColumn get photoType => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get photoKey => text().nullable()();
  TextColumn get photoState => text().withDefault(const Constant('none'))();

  @override
  Set<Column> get primaryKey => {clientId};
}

/// Small JSON blobs: the /me payload (profile, targets, latest weight).
class Kv extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Foods, Slots, MealLogs, Kv, Exercises, WorkoutSessions, WorkoutSets, Checkins, MealTemplates])
class AppDb extends _$AppDb {
  AppDb([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'bulkup'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(exercises);
        await m.createTable(workoutSessions);
        await m.createTable(workoutSets);
      }
      if (from < 3) await m.createTable(checkins);
      if (from < 4) await m.createTable(mealTemplates);
      if (from < 5 && from >= 3) {
        await m.addColumn(checkins, checkins.photoType);
        await m.addColumn(checkins, checkins.photoPath);
        await m.addColumn(checkins, checkins.photoKey);
        await m.addColumn(checkins, checkins.photoState);
      }
    },
  );

  // ---- key/value ----
  Future<Map<String, dynamic>?> readJson(String key) async {
    final row = await (select(kv)..where((t) => t.key.equals(key))).getSingleOrNull();
    return row == null ? null : jsonDecode(row.value) as Map<String, dynamic>;
  }

  Stream<Map<String, dynamic>?> watchJson(String key) => (select(kv)..where((t) => t.key.equals(key)))
      .watchSingleOrNull()
      .map((r) => r == null ? null : jsonDecode(r.value) as Map<String, dynamic>);

  Future<void> writeJson(String key, Map<String, dynamic> value) =>
      into(kv).insertOnConflictUpdate(KvCompanion.insert(key: key, value: jsonEncode(value)));

  // ---- meal logs ----
  Stream<List<MealLog>> watchDay(String date) =>
      (select(mealLogs)
            ..where((t) => t.logDate.equals(date) & t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm.asc(t.updatedAt)]))
          .watch();

  /// Unsynced rows across meal logs and workouts.
  Stream<int> watchPendingCount() => customSelect(
    'SELECT (SELECT COUNT(*) FROM meal_logs WHERE dirty = 1)'
    ' + (SELECT COUNT(*) FROM workout_sessions WHERE dirty = 1)'
    ' + (SELECT COUNT(*) FROM workout_sets WHERE dirty = 1)'
    ' + (SELECT COUNT(*) FROM checkins WHERE dirty = 1) AS c',
    readsFrom: {mealLogs, workoutSessions, workoutSets, checkins},
  ).map((r) => r.read<int>('c')).watchSingle();

  Future<List<MealLog>> pending({int limit = 500}) =>
      (select(mealLogs)
            ..where((t) => t.dirty.equals(true))
            ..orderBy([(t) => OrderingTerm.asc(t.updatedAt)])
            ..limit(limit))
          .get();

  /// Logged dates within [from]..[to] (inclusive), for the week strip.
  Stream<Set<String>> watchLoggedDates(String from, String to) {
    final q = selectOnly(mealLogs, distinct: true)
      ..addColumns([mealLogs.logDate])
      ..where(
        mealLogs.deleted.equals(false) &
            mealLogs.logDate.isBiggerOrEqualValue(from) &
            mealLogs.logDate.isSmallerOrEqualValue(to),
      );
    return q.map((r) => r.read(mealLogs.logDate)!).watch().map((l) => l.toSet());
  }

  Stream<List<Checkin>> watchCheckins() => (select(checkins)..orderBy([(t) => OrderingTerm.desc(t.weekStart)])).watch();

  // ---- workouts ----
  Stream<WorkoutSession?> watchActiveSession() =>
      (select(workoutSessions)
            ..where((t) => t.endedAt.isNull() & t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
            ..limit(1))
          .watchSingleOrNull();

  Stream<List<WorkoutSet>> watchSets(String sessionClientId) =>
      (select(workoutSets)
            ..where((t) => t.sessionClientId.equals(sessionClientId) & t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
          .watch();

  Future<List<WorkoutSet>> setsOf(String sessionClientId) =>
      (select(workoutSets)
            ..where((t) => t.sessionClientId.equals(sessionClientId) & t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
          .get();

  /// Finished sessions, newest first, with set count, volume and exercises.
  Stream<List<SessionSummary>> watchHistory({int limit = 50}) =>
      customSelect(
        'SELECT s.client_id, s.started_at, s.ended_at, COUNT(w.client_id) AS n, '
        "COALESCE(SUM(CASE WHEN w.set_type != 'warmup' THEN w.reps * w.weight_kg ELSE 0 END), 0) AS vol, "
        "COALESCE(GROUP_CONCAT(DISTINCT w.exercise_name), '') AS names "
        'FROM workout_sessions s LEFT JOIN workout_sets w ON w.session_client_id = s.client_id AND w.deleted = 0 '
        'WHERE s.deleted = 0 AND s.ended_at IS NOT NULL '
        'GROUP BY s.client_id ORDER BY s.started_at DESC LIMIT ?',
        variables: [Variable.withInt(limit)],
        readsFrom: {workoutSessions, workoutSets},
      ).map((r) {
        final names = r.read<String>('names');
        return SessionSummary(
          clientId: r.read<String>('client_id'),
          startedAt: r.read<String>('started_at'),
          endedAt: r.read<String?>('ended_at'),
          sets: r.read<int>('n'),
          volumeKg: r.read<double>('vol'),
          exercises: names.isEmpty ? const [] : names.split(','),
        );
      }).watch();

  /// Working sets of finished sessions (warm-ups excluded), for strength trends.
  Stream<List<WorkSet>> watchWorkSets() =>
      customSelect(
            'SELECT w.exercise_id, w.exercise_name, w.reps, w.weight_kg, substr(s.started_at, 1, 10) AS day '
            'FROM workout_sets w JOIN workout_sessions s ON s.client_id = w.session_client_id '
            "WHERE w.deleted = 0 AND s.deleted = 0 AND s.ended_at IS NOT NULL AND w.set_type != 'warmup'",
            readsFrom: {workoutSets, workoutSessions},
          )
          .map(
            (r) => WorkSet(
              r.read<String>('exercise_id'),
              r.read<String>('exercise_name'),
              r.read<String>('day'),
              r.read<int>('reps'),
              r.read<double>('weight_kg'),
            ),
          )
          .watch();

  /// Logged kcal and protein per day with any food, for [from]..[to] (YYYY-MM-DD, inclusive).
  Stream<List<({double kcal, double protein})>> watchDayTotals(String from, String to) => customSelect(
    'SELECT SUM(kcal) AS k, SUM(protein) AS p FROM meal_logs '
    'WHERE deleted = 0 AND log_date >= ? AND log_date <= ? GROUP BY log_date',
    variables: [Variable.withString(from), Variable.withString(to)],
    readsFrom: {mealLogs},
  ).map((r) => (kcal: r.read<double>('k'), protein: r.read<double>('p'))).watch();

  /// Finished sessions started between [from] and [to] (inclusive).
  Stream<int> watchWorkoutCount(String from, String to) => customSelect(
    'SELECT COUNT(*) AS n FROM workout_sessions WHERE deleted = 0 AND ended_at IS NOT NULL '
    'AND substr(started_at, 1, 10) >= ? AND substr(started_at, 1, 10) <= ?',
    variables: [Variable.withString(from), Variable.withString(to)],
    readsFrom: {workoutSessions},
  ).map((r) => r.read<int>('n')).watch().map((l) => l.single);

  /// Most recent day before [date] that has food in [slotId] (null if none).
  Stream<String?> watchRepeatSource(String date, String slotId) => customSelect(
    'SELECT MAX(log_date) AS d FROM meal_logs WHERE deleted = 0 AND slot_id = ? AND log_date < ?',
    variables: [Variable.withString(slotId), Variable.withString(date)],
    readsFrom: {mealLogs},
  ).map((r) => r.read<String?>('d')).watch().map((l) => l.single);

  /// "date|slotId" for every slot with food from [from] on (YYYY-MM-DD).
  Stream<Set<String>> watchLoggedSlotKeys(String from) => customSelect(
    'SELECT DISTINCT log_date, slot_id FROM meal_logs WHERE deleted = 0 AND slot_id IS NOT NULL AND log_date >= ?',
    variables: [Variable.withString(from)],
    readsFrom: {mealLogs},
  ).map((r) => '${r.read<String>('log_date')}|${r.read<String>('slot_id')}').watch().map((l) => l.toSet());

  Stream<List<MealTemplate>> watchTemplates() =>
      (select(mealTemplates)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();

  /// Foods the Appetite Engine can suggest (dense or liquid).
  Stream<List<Food>> watchSuggestionFoods() =>
      (select(foods)..where((f) => f.isDense.equals(true) | f.isLiquid.equals(true))).watch();

  /// kcal of each (day, slot) meal logged from [from] on, for the person's usual meal size.
  Stream<List<double>> watchMealKcal(String from) => customSelect(
    'SELECT SUM(kcal) AS k FROM meal_logs WHERE deleted = 0 AND slot_id IS NOT NULL AND log_date >= ? '
    'GROUP BY log_date, slot_id',
    variables: [Variable.withString(from)],
    readsFrom: {mealLogs},
  ).map((r) => r.read<double>('k')).watch();

  Future<void> wipe() => transaction(() async {
    for (final t in allTables) {
      await delete(t).go();
    }
  });
}
