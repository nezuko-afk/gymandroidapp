import 'dart:convert';

import 'package:drift/drift.dart';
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

/// Small JSON blobs: the /me payload (profile, targets, latest weight).
class Kv extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Foods, Slots, MealLogs, Kv])
class AppDb extends _$AppDb {
  AppDb([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'bulkup'));

  @override
  int get schemaVersion => 1;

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

  Stream<int> watchPendingCount() {
    final c = mealLogs.clientId.count();
    return (selectOnly(mealLogs)
          ..addColumns([c])
          ..where(mealLogs.dirty.equals(true)))
        .map((r) => r.read(c) ?? 0)
        .watchSingle();
  }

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

  Future<void> wipe() => transaction(() async {
    for (final t in allTables) {
      await delete(t).go();
    }
  });
}
