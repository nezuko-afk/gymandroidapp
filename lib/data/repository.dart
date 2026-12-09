import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../core/clock.dart';
import '../core/cookshare.dart';
import '../core/templates.dart';
import '../core/nutrition.dart';
import 'api.dart';
import 'photos.dart';
import 'db.dart';

class UnitOption {
  final String unit;
  final double grams;
  const UnitOption(this.unit, this.grams);
}

extension FoodX on Food {
  List<UnitOption> get units => (jsonDecode(unitsJson) as List)
      .map((u) => UnitOption('${u['unit']}', asDouble(u['grams'])))
      .where((u) => u.grams > 0)
      .toList();

  Macros macrosFor(double grams) =>
      Macros.forGrams(grams: grams, kcal100: kcal100, protein100: protein100, carbs100: carbs100, fat100: fat100);
}

class SyncResult {
  final int pushed, rejected;
  final bool targetsChanged;
  const SyncResult({this.pushed = 0, this.rejected = 0, this.targetsChanged = false});
}

/// All reads and writes the screens need. Local-first: writes land in the
/// phone database and are pushed by [sync]; reads come from the database
/// and are refreshed from the server when online.
class Repository {
  Repository(this.db, this.api, {PutBytes? putBytes}) : _putBytes = putBytes ?? httpPutBytes;

  final AppDb db;
  final Api api;
  final PutBytes _putBytes;
  static const _uuid = Uuid();
  Future<SyncResult>? _inFlight;

  // ---------------- profile ----------------

  /// Fetches /me. Returns false when the user has no profile yet.
  Future<bool> refreshMe() async {
    try {
      final me = await api.get('/me') as Map<String, dynamic>;
      await _storeMe(me);
      return true;
    } on ApiException catch (e) {
      if (e.isNotFound) return false;
      rethrow;
    }
  }

  Future<bool> hasLocalProfile() async => (await db.readJson('me'))?['profile'] != null;

  /// POST /onboarding. Returns the stored /me payload plus `calc` (bmr, tdee).
  Future<Map<String, dynamic>> onboard(Map<String, dynamic> body) async {
    final res = await api.post('/onboarding', body) as Map<String, dynamic>;
    await _storeMe(res);
    return res;
  }

  Future<void> _storeMe(Map<String, dynamic> me) async {
    final slots = (me['meal_slots'] as List? ?? []).cast<Map<String, dynamic>>();
    await db.transaction(() async {
      await db.writeJson('me', me);
      await db.delete(db.slots).go();
      for (final s in slots) {
        await db
            .into(db.slots)
            .insert(
              SlotsCompanion.insert(
                id: '${s['ROWID']}',
                name: '${s['name']}',
                timeHhmm: '${s['time_hhmm'] ?? '00:00'}',
                sortOrder: asInt(s['sort_order']),
              ),
            );
      }
    });
  }

  Stream<Map<String, dynamic>?> watchMe() => db.watchJson('me');

  Stream<List<Slot>> watchSlots() => (db.select(db.slots)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).watch();

  // ---------------- foods ----------------

  Future<List<Food>> searchLocal(String q) {
    final like = '%${q.trim()}%';
    return (db.select(db.foods)
          ..where((f) => f.name.like(like) | f.nameLocal.like(like))
          ..orderBy([(f) => OrderingTerm.asc(f.name)])
          ..limit(30))
        .get();
  }

  /// Server search; results are cached for offline use.
  Future<List<Food>> searchRemote(String q, {bool denseOnly = false}) async {
    final res = await api.get('/foods', {'q': q.trim(), if (denseOnly) 'dense': 'true'}) as Map<String, dynamic>;
    final foods = (res['foods'] as List).cast<Map<String, dynamic>>().map(_foodFromJson).toList();
    await db.batch((b) => b.insertAllOnConflictUpdate(db.foods, foods));
    return foods;
  }

  /// Fetches every dense/liquid food (with units) into the phone, so suggestions also work offline.
  Future<void> refreshSuggestionFoods() async {
    final res = await api.get('/foods/suggest') as Map<String, dynamic>;
    final foods = (res['foods'] as List).cast<Map<String, dynamic>>().map(_foodFromJson).toList();
    await db.batch((b) => b.insertAllOnConflictUpdate(db.foods, foods));
  }

  Future<Food?> foodById(String id, {bool fetchIfMissing = true}) async {
    final local = await (db.select(db.foods)..where((f) => f.id.equals(id))).getSingleOrNull();
    if (local != null || !fetchIfMissing) return local;
    try {
      final f = _foodFromJson(await api.get('/foods/$id') as Map<String, dynamic>);
      await db.into(db.foods).insertOnConflictUpdate(f);
      return f;
    } on ApiException {
      return null;
    }
  }

  static Food _foodFromJson(Map<String, dynamic> j) => Food(
    id: '${j['ROWID']}',
    name: '${j['name']}',
    nameLocal: j['name_local'] as String?,
    category: j['category'] as String?,
    kcal100: asDouble(j['kcal_100g']),
    protein100: asDouble(j['protein_100g']),
    carbs100: asDouble(j['carbs_100g']),
    fat100: asDouble(j['fat_100g']),
    isDense: asBool(j['is_dense']),
    isLiquid: asBool(j['is_liquid']),
    unitsJson: jsonEncode(j['units'] ?? const []),
  );

  // ---------------- meal log ----------------

  Stream<List<MealLog>> watchDay(String date) => db.watchDay(date);
  Stream<int> watchPending() => db.watchPendingCount();

  /// Returns the new entry's client id.
  Future<String> addLog({
    required Food food,
    required String date,
    required String? slotId,
    required String unit,
    required double qty,
    required double grams,
  }) async {
    final m = food.macrosFor(grams);
    final id = _uuid.v4();
    await db
        .into(db.mealLogs)
        .insert(
          MealLogsCompanion.insert(
            clientId: id,
            logDate: date,
            slotId: Value(slotId),
            foodId: food.id,
            foodName: food.name,
            unit: Value(unit),
            qty: Value(qty),
            grams: grams,
            kcal: m.kcal,
            protein: m.protein,
            carbs: m.carbs,
            fat: m.fat,
            updatedAt: Ist.stamp(),
          ),
        );
    return id;
  }

  /// What the person usually eats, per slot: each slot's most recent day with food before [forDate].
  Future<List<MenuSlot>> usualMenu(List<Slot> slots, String forDate) async {
    final out = <MenuSlot>[];
    for (final s in slots) {
      final from = await db.watchRepeatSource(forDate, s.id).first;
      if (from == null) continue;
      final logs =
          await (db.select(db.mealLogs)
                ..where((t) => t.logDate.equals(from) & t.slotId.equals(s.id) & t.deleted.equals(false))
                ..orderBy([(t) => OrderingTerm.asc(t.updatedAt)]))
              .get();
      final lines = <MenuLine>[];
      for (final l in logs) {
        final food = await foodById(l.foodId, fetchIfMissing: false);
        lines.add(MenuLine(name: l.foodName, local: food?.nameLocal, unit: l.unit, qty: l.qty));
      }
      out.add(MenuSlot(name: s.name, timeHhmm: s.timeHhmm, lines: lines));
    }
    return out;
  }

  /// Copies the last time this slot had food (an earlier day) onto [date].
  /// Returns the new entries' client ids and the day copied from; null if there is nothing to copy.
  Future<({List<String> ids, String from})?> repeatSlot({required String date, required String slotId}) async {
    final from = await db.watchRepeatSource(date, slotId).first;
    if (from == null) return null;
    final src = await (db.select(
      db.mealLogs,
    )..where((t) => t.logDate.equals(from) & t.slotId.equals(slotId) & t.deleted.equals(false))).get();
    if (src.isEmpty) return null;
    final ids = <String>[];
    await db.transaction(() async {
      for (final l in src) {
        final id = _uuid.v4();
        ids.add(id);
        await db
            .into(db.mealLogs)
            .insert(
              MealLogsCompanion.insert(
                clientId: id,
                logDate: date,
                slotId: Value(slotId),
                foodId: l.foodId,
                foodName: l.foodName,
                unit: Value(l.unit),
                qty: Value(l.qty),
                grams: l.grams,
                kcal: l.kcal,
                protein: l.protein,
                carbs: l.carbs,
                fat: l.fat,
                updatedAt: Ist.stamp(),
              ),
            );
      }
    });
    return (ids: ids, from: from);
  }

  // ---------------- saved meals (templates) ----------------

  Stream<List<MealTemplate>> watchTemplates() => db.watchTemplates();

  /// Saves [items] (entries from one slot) as a reusable meal.
  Future<void> saveTemplate(String name, List<MealLog> items) => db
      .into(db.mealTemplates)
      .insert(
        MealTemplatesCompanion.insert(
          id: _uuid.v4(),
          name: name.trim(),
          itemsJson: encodeItems([
            for (final l in items)
              TemplateItem(
                foodId: l.foodId,
                foodName: l.foodName,
                unit: l.unit,
                qty: l.qty,
                grams: l.grams,
                kcal: l.kcal,
                protein: l.protein,
                carbs: l.carbs,
                fat: l.fat,
              ),
          ]),
          createdAt: Ist.stamp(),
        ),
      );

  Future<void> deleteTemplate(String id) => (db.delete(db.mealTemplates)..where((t) => t.id.equals(id))).go();

  /// Puts back a template removed by [deleteTemplate].
  Future<void> restoreTemplate(MealTemplate t) => db.into(db.mealTemplates).insertOnConflictUpdate(t);

  /// Adds every food of a saved meal to [slotId] on [date]; returns the new entries' client ids.
  Future<List<String>> applyTemplate(MealTemplate t, {required String date, required String slotId}) async {
    final ids = <String>[];
    await db.transaction(() async {
      for (final i in decodeItems(t.itemsJson)) {
        final id = _uuid.v4();
        ids.add(id);
        await db
            .into(db.mealLogs)
            .insert(
              MealLogsCompanion.insert(
                clientId: id,
                logDate: date,
                slotId: Value(slotId),
                foodId: i.foodId,
                foodName: i.foodName,
                unit: Value(i.unit),
                qty: Value(i.qty),
                grams: i.grams,
                kcal: i.kcal,
                protein: i.protein,
                carbs: i.carbs,
                fat: i.fat,
                updatedAt: Ist.stamp(),
              ),
            );
      }
    });
    return ids;
  }

  Future<void> updateLog(
    MealLog log, {
    required String unit,
    required double qty,
    required double grams,
    String? slotId,
  }) async {
    final food = await foodById(log.foodId, fetchIfMissing: false);
    final m =
        food?.macrosFor(grams) ??
        // Food not cached: scale the macros we already have.
        Macros(
          kcal: log.kcal * grams / log.grams,
          protein: log.protein * grams / log.grams,
          carbs: log.carbs * grams / log.grams,
          fat: log.fat * grams / log.grams,
        );
    await (db.update(db.mealLogs)..where((t) => t.clientId.equals(log.clientId))).write(
      MealLogsCompanion(
        unit: Value(unit),
        qty: Value(qty),
        grams: Value(grams),
        slotId: Value(slotId ?? log.slotId),
        kcal: Value(m.kcal),
        protein: Value(m.protein),
        carbs: Value(m.carbs),
        fat: Value(m.fat),
        updatedAt: Value(Ist.stamp()),
        dirty: const Value(true),
        syncError: const Value(null),
      ),
    );
  }

  /// Soft delete; the row is removed locally once the server has the delete.
  Future<void> deleteLog(String clientId) => (db.update(db.mealLogs)..where((t) => t.clientId.equals(clientId))).write(
    MealLogsCompanion(deleted: const Value(true), dirty: const Value(true), updatedAt: Value(Ist.stamp())),
  );

  /// Puts back an entry removed by [deleteLog], even if the removal has
  /// already synced (the server re-creates it from the same client id).
  Future<void> restoreLog(MealLog log) => db
      .into(db.mealLogs)
      .insertOnConflictUpdate(
        log.copyWith(deleted: false, dirty: true, updatedAt: Ist.stamp(), syncError: const Value(null)),
      );

  // ---------------- workouts ----------------

  /// The exercise catalogue; fetched once and cached for offline use.
  Future<List<Exercise>> exercises({bool refresh = false}) async {
    final local = await (db.select(db.exercises)..orderBy([(e) => OrderingTerm.asc(e.name)])).get();
    if (local.isNotEmpty && !refresh) return local;
    try {
      final res = await api.get('/exercises') as Map<String, dynamic>;
      final list = (res['exercises'] as List).cast<Map<String, dynamic>>().map(
        (j) => Exercise(
          id: '${j['ROWID']}',
          name: '${j['name']}',
          muscleGroup: '${j['muscle_group'] ?? ''}',
          equipment: j['equipment'] as String?,
        ),
      );
      await db.batch((b) => b.insertAllOnConflictUpdate(db.exercises, list.toList()));
      return await (db.select(db.exercises)..orderBy([(e) => OrderingTerm.asc(e.name)])).get();
    } on ApiException {
      if (local.isNotEmpty) return local;
      rethrow;
    }
  }

  Stream<WorkoutSession?> watchActiveSession() => db.watchActiveSession();
  Stream<List<WorkoutSet>> watchSets(String sessionClientId) => db.watchSets(sessionClientId);
  Stream<List<SessionSummary>> watchHistory() => db.watchHistory();

  Future<WorkoutSession?> sessionById(String clientId) =>
      (db.select(db.workoutSessions)..where((t) => t.clientId.equals(clientId))).getSingleOrNull();

  /// Starts a session, or returns the one already in progress.
  Future<String> startSession() async {
    final active = await db.watchActiveSession().first;
    if (active != null) return active.clientId;
    final id = _uuid.v4();
    await db.into(db.workoutSessions).insert(WorkoutSessionsCompanion.insert(clientId: id, startedAt: Ist.stamp()));
    return id;
  }

  Future<void> _touchSession(String id, WorkoutSessionsCompanion c) async {
    final cur = await sessionById(id);
    if (cur == null) return;
    await (db.update(
      db.workoutSessions,
    )..where((t) => t.clientId.equals(id))).write(c.copyWith(rev: Value(cur.rev + 1), dirty: const Value(true)));
  }

  /// Ends the session. An empty session is thrown away instead.
  Future<void> finishSession(String id) async {
    if ((await db.setsOf(id)).isEmpty) return discardSession(id);
    await _touchSession(id, WorkoutSessionsCompanion(endedAt: Value(Ist.stamp())));
  }

  /// Deletes a session and its sets (in progress or from history).
  Future<void> discardSession(String id) => db.transaction(() async {
    final sets = await (db.select(db.workoutSets)..where((t) => t.sessionClientId.equals(id))).get();
    for (final st in sets) {
      await (db.update(db.workoutSets)..where((t) => t.clientId.equals(st.clientId))).write(
        WorkoutSetsCompanion(deleted: const Value(true), dirty: const Value(true), rev: Value(st.rev + 1)),
      );
    }
    await _touchSession(id, const WorkoutSessionsCompanion(deleted: Value(true)));
  });

  Future<void> addSet({
    required String sessionClientId,
    required Exercise exercise,
    required int reps,
    required double weightKg,
    String setType = 'normal',
  }) async {
    final same = (await db.setsOf(sessionClientId)).where((x) => x.exerciseId == exercise.id);
    await db
        .into(db.workoutSets)
        .insert(
          WorkoutSetsCompanion.insert(
            clientId: _uuid.v4(),
            sessionClientId: sessionClientId,
            exerciseId: exercise.id,
            exerciseName: exercise.name,
            setNo: min(same.length + 1, 100),
            reps: reps,
            weightKg: weightKg,
            setType: Value(setType),
            seq: DateTime.now().microsecondsSinceEpoch,
          ),
        );
  }

  Future<void> updateSet(WorkoutSet set, {required int reps, required double weightKg, required String setType}) =>
      (db.update(db.workoutSets)..where((t) => t.clientId.equals(set.clientId))).write(
        WorkoutSetsCompanion(
          reps: Value(reps),
          weightKg: Value(weightKg),
          setType: Value(setType),
          rev: Value(set.rev + 1),
          dirty: const Value(true),
          syncError: const Value(null),
        ),
      );

  Future<void> deleteSet(WorkoutSet set) => (db.update(db.workoutSets)..where((t) => t.clientId.equals(set.clientId)))
      .write(WorkoutSetsCompanion(deleted: const Value(true), dirty: const Value(true), rev: Value(set.rev + 1)));

  /// Puts back a set removed by [deleteSet].
  Future<void> restoreSet(WorkoutSet set) => db
      .into(db.workoutSets)
      .insertOnConflictUpdate(
        set.copyWith(deleted: false, dirty: true, rev: set.rev + 2, syncError: const Value(null)),
      );

  /// The sets from the most recent other session that included [exerciseId].
  Future<List<WorkoutSet>> lastTime(String exerciseId, {String? excludingSession}) async {
    final q =
        db.select(db.workoutSets).join([
            innerJoin(db.workoutSessions, db.workoutSessions.clientId.equalsExp(db.workoutSets.sessionClientId)),
          ])
          ..where(
            db.workoutSets.exerciseId.equals(exerciseId) &
                db.workoutSets.deleted.equals(false) &
                db.workoutSessions.deleted.equals(false) &
                (excludingSession == null
                    ? const Constant(true)
                    : db.workoutSets.sessionClientId.equals(excludingSession).not()),
          )
          ..orderBy([OrderingTerm.desc(db.workoutSessions.startedAt), OrderingTerm.desc(db.workoutSets.seq)]);
    final rows = (await q.get()).map((r) => r.readTable(db.workoutSets)).toList();
    if (rows.isEmpty) return const [];
    final latest = rows.first.sessionClientId;
    return rows.where((r) => r.sessionClientId == latest).toList().reversed.toList();
  }

  Future<void> _syncWorkouts() async {
    while (true) {
      final sessions =
          await (db.select(db.workoutSessions)
                ..where((t) => t.dirty.equals(true))
                ..limit(100))
              .get();
      final sets =
          await (db.select(db.workoutSets)
                ..where((t) => t.dirty.equals(true))
                ..orderBy([(t) => OrderingTerm.asc(t.seq)])
                ..limit(1000))
              .get();
      if (sessions.isEmpty && sets.isEmpty) return;

      final res = await api.post('/sync', {
        'workout_sessions': [
          for (final s in sessions)
            {
              'client_id': s.clientId,
              'started_at': s.startedAt,
              'ended_at': s.endedAt,
              if (s.notes != null) 'notes': s.notes,
              if (s.deleted) 'deleted': true,
            },
        ],
        'workout_sets': [
          for (final st in sets)
            {
              'client_id': st.clientId,
              'session_client_id': st.sessionClientId,
              'exercise_id': st.exerciseId,
              'set_no': st.setNo.clamp(1, 100),
              'reps': st.reps,
              'weight_kg': st.weightKg,
              'set_type': st.setType,
              if (st.deleted) 'deleted': true,
            },
        ],
      }) as Map<String, dynamic>;

      final rejected = {
        for (final r in (res['rejected'] as List? ?? []).cast<Map<String, dynamic>>())
          '${r['client_id']}': '${r['reason']}',
      };
      await db.transaction(() async {
        for (final s in sessions) {
          final same = db.workoutSessions.clientId.equals(s.clientId) & db.workoutSessions.rev.equals(s.rev);
          if (s.deleted) {
            await (db.delete(db.workoutSessions)..where((_) => same)).go();
          } else {
            await (db.update(
              db.workoutSessions,
            )..where((_) => same)).write(const WorkoutSessionsCompanion(dirty: Value(false)));
          }
        }
        for (final st in sets) {
          final same = db.workoutSets.clientId.equals(st.clientId) & db.workoutSets.rev.equals(st.rev);
          if (st.deleted && !rejected.containsKey(st.clientId)) {
            await (db.delete(db.workoutSets)..where((_) => same)).go();
          } else {
            await (db.update(db.workoutSets)..where((_) => same)).write(
              WorkoutSetsCompanion(dirty: const Value(false), syncError: Value(rejected[st.clientId])),
            );
          }
        }
      });
      if (sessions.length < 100 && sets.length < 1000) return;
    }
  }

  /// Pulls recent sessions from the server (e.g. after a reinstall) and
  /// merges them. Unsynced local changes always win.
  Future<void> pullWorkouts({int days = 60}) async {
    final to = Ist.today();
    final from = Ist.date(Ist.parseDate(to).subtract(Duration(days: days)));
    final res = await api.get('/workouts', {'from': from, 'to': to}) as Map<String, dynamic>;
    final server = (res['sessions'] as List).cast<Map<String, dynamic>>();
    final names = {for (final e in await exercises().catchError((_) => <Exercise>[])) e.id: e.name};

    await db.transaction(() async {
      final serverIds = <String>{};
      for (final j in server) {
        final cid = '${j['client_id']}';
        serverIds.add(cid);
        final local = await sessionById(cid);
        if (local != null && local.dirty) continue;
        await db
            .into(db.workoutSessions)
            .insertOnConflictUpdate(
              WorkoutSessionsCompanion.insert(
                clientId: cid,
                startedAt: '${j['started_at']}'.substring(0, 19),
                endedAt: Value(j['ended_at'] == null ? null : '${j['ended_at']}'.substring(0, 19)),
                notes: Value(j['notes'] as String?),
                dirty: const Value(false),
              ),
            );
        final localSets = {
          for (final st in await (db.select(db.workoutSets)..where((t) => t.sessionClientId.equals(cid))).get())
            st.clientId: st,
        };
        final seen = <String>{};
        var i = 0;
        for (final st in (j['sets'] as List? ?? []).cast<Map<String, dynamic>>()) {
          final scid = '${st['client_id']}';
          seen.add(scid);
          i++;
          final l = localSets[scid];
          if (l != null && l.dirty) continue;
          final exId = '${st['exercise_id'] ?? ''}';
          await db
              .into(db.workoutSets)
              .insertOnConflictUpdate(
                WorkoutSetsCompanion.insert(
                  clientId: scid,
                  sessionClientId: cid,
                  exerciseId: exId,
                  exerciseName: l?.exerciseName ?? names[exId] ?? 'Exercise',
                  setNo: asInt(st['set_no']),
                  reps: asInt(st['reps']),
                  weightKg: asDouble(st['weight_kg']),
                  setType: Value('${st['set_type'] ?? 'normal'}'),
                  seq: l?.seq ?? i,
                  dirty: const Value(false),
                ),
              );
        }
        for (final l in localSets.values) {
          if (!l.dirty && !seen.contains(l.clientId)) {
            await (db.delete(db.workoutSets)..where((t) => t.clientId.equals(l.clientId))).go();
          }
        }
      }
      // Synced locally, inside the window, but gone on the server → deleted elsewhere.
      final stale = await (db.select(
        db.workoutSessions,
      )..where((t) => t.dirty.equals(false) & t.startedAt.isBiggerOrEqualValue('$from 00:00:00'))).get();
      for (final s in stale.where((s) => !serverIds.contains(s.clientId))) {
        await (db.delete(db.workoutSets)..where((t) => t.sessionClientId.equals(s.clientId))).go();
        await (db.delete(db.workoutSessions)..where((t) => t.clientId.equals(s.clientId))).go();
      }
    });
  }

  // ---------------- check-ins ----------------

  Stream<List<Checkin>> watchCheckins() => db.watchCheckins();

  /// Saves this week's weigh-in (one per week: a second save edits it).
  /// A new [photoPath] (a file the app owns) is queued for upload on the next sync.
  Future<void> saveCheckin({
    required String weekStart,
    required double weightKg,
    double? waistCm,
    String? note,
    String? photoPath,
    String? photoType,
  }) async {
    final cur = await (db.select(db.checkins)..where((t) => t.weekStart.equals(weekStart))).getSingleOrNull();
    if (cur == null) {
      await db
          .into(db.checkins)
          .insert(
            CheckinsCompanion.insert(
              clientId: _uuid.v4(),
              weekStart: weekStart,
              weightKg: weightKg,
              waistCm: Value(waistCm),
              note: Value(note),
              photoType: Value(photoPath == null ? null : photoType),
              photoPath: Value(photoPath),
              photoState: Value(photoPath == null ? 'none' : 'pending'),
            ),
          );
    } else {
      await (db.update(db.checkins)..where((t) => t.clientId.equals(cur.clientId))).write(
        CheckinsCompanion(
          weightKg: Value(weightKg),
          waistCm: Value(waistCm),
          note: Value(note),
          rev: Value(cur.rev + 1),
          dirty: const Value(true),
          // A replaced photo goes up under a new key; the old one stays in the bucket.
          photoType: photoPath == null ? const Value.absent() : Value(photoType),
          photoPath: photoPath == null ? const Value.absent() : Value(photoPath),
          photoKey: photoPath == null ? const Value.absent() : const Value(null),
          photoState: photoPath == null ? const Value.absent() : const Value('pending'),
        ),
      );
    }
  }

  /// Returns true if the server changed the calorie target.
  Future<bool> _syncCheckins() async {
    final rows =
        await (db.select(db.checkins)
              ..where((t) => t.dirty.equals(true))
              ..limit(20))
            .get();
    if (rows.isEmpty) return false;
    final ready = [for (final c in rows) await _uploadPhoto(c)];
    final res = await api.post('/sync', {
      'checkins': [
        for (final c in ready)
          {
            'client_id': c.clientId,
            'week_start': c.weekStart,
            'weight_kg': c.weightKg,
            if (c.waistCm != null) 'waist_cm': c.waistCm,
            if (c.note != null && c.note!.isNotEmpty) 'note': c.note,
            if (c.photoState == 'uploaded' && c.photoKey != null) ...{
              'photo_key': c.photoKey,
              'photo_type': c.photoType,
            },
          },
      ],
    }) as Map<String, dynamic>;
    await db.transaction(() async {
      for (final c in ready) {
        // A photo still waiting to upload keeps the row dirty so the next sync tries again.
        await (db.update(db.checkins)..where((t) => t.clientId.equals(c.clientId) & t.rev.equals(c.rev))).write(
          CheckinsCompanion(dirty: Value(c.photoState == 'pending')),
        );
      }
    });
    await refreshMe();
    return res['targets_changed'] != null;
  }

  /// Uploads a queued photo straight to the bucket. Offline or any failure leaves it queued.
  Future<Checkin> _uploadPhoto(Checkin c) async {
    if (c.photoState != 'pending' || c.photoPath == null) return c;
    final file = File(c.photoPath!);
    if (!await file.exists()) {
      await (db.update(db.checkins)..where((t) => t.clientId.equals(c.clientId))).write(
        const CheckinsCompanion(photoState: Value('none'), photoPath: Value(null), photoType: Value(null)),
      );
      return c.copyWith(photoState: 'none', photoPath: const Value(null), photoType: const Value(null));
    }
    try {
      final slot = await api.post('/photos/upload-url', {
        'client_id': '${c.clientId}-${c.rev}',
        'week_start': c.weekStart,
        'photo_type': c.photoType ?? 'front',
      }) as Map<String, dynamic>;
      final headers = {for (final e in (slot['headers'] as Map).entries) '${e.key}': '${e.value}'};
      final code = await _putBytes(Uri.parse('${slot['url']}'), headers, await file.readAsBytes());
      if (code < 200 || code >= 300) return c;
      final key = '${slot['key']}';
      await (db.update(db.checkins)..where((t) => t.clientId.equals(c.clientId))).write(
        CheckinsCompanion(photoKey: Value(key), photoState: const Value('uploaded')),
      );
      return c.copyWith(photoKey: Value(key), photoState: 'uploaded');
    } on ApiException {
      return c;
    }
  }

  /// Pulls the server's check-ins (first run, reinstall, other phone).
  /// Unsynced local edits win.
  Future<void> pullCheckins() async {
    final res = await api.get('/checkins', {'n': '52'}) as Map<String, dynamic>;
    await db.transaction(() async {
      for (final j in (res['checkins'] as List).cast<Map<String, dynamic>>()) {
        final cid = '${j['client_id']}';
        final week = '${j['week_start']}'.substring(0, 10);
        final local = await (db.select(
          db.checkins,
        )..where((t) => t.clientId.equals(cid) | t.weekStart.equals(week))).get();
        if (local.any((l) => l.dirty)) continue;
        for (final l in local.where((l) => l.clientId != cid)) {
          await (db.delete(db.checkins)..where((t) => t.clientId.equals(l.clientId))).go();
        }
        await db
            .into(db.checkins)
            .insertOnConflictUpdate(
              CheckinsCompanion.insert(
                clientId: cid,
                weekStart: week,
                weightKg: asDouble(j['weight_kg']),
                waistCm: Value(j['waist_cm'] == null ? null : asDouble(j['waist_cm'])),
                note: Value(j['note'] as String?),
                photoKey: Value(j['photo_key'] as String?),
                photoType: Value(j['photo_type'] as String?),
                photoState: Value(j['photo_key'] == null ? 'none' : 'uploaded'),
                dirty: const Value(false),
              ),
            );
      }
    });
  }

  // ---------------- sync ----------------

  /// Pushes dirty rows to POST /sync. Concurrent calls share one run.
  Future<SyncResult> sync() => _inFlight ??= _sync().whenComplete(() => _inFlight = null);

  Future<SyncResult> _sync() async {
    var pushed = 0, rejectedCount = 0;
    var targetsChanged = false;
    await _syncWorkouts();
    if (await _syncCheckins()) targetsChanged = true;
    while (true) {
      final batch = await db.pending(limit: 500);
      if (batch.isEmpty) break;

      final res = await api.post('/sync', {
        'meal_logs': [
          for (final l in batch)
            {
              'client_id': l.clientId,
              'log_date': l.logDate,
              'slot_id': l.slotId,
              'food_id': l.foodId,
              if (l.unit != null) 'unit': l.unit,
              if (l.qty != null) 'qty': l.qty,
              'grams': l.grams,
              'client_updated_at': l.updatedAt,
              if (l.deleted) 'deleted': true,
            },
        ],
      }) as Map<String, dynamic>;

      final rejected = {
        for (final r in (res['rejected'] as List? ?? []).cast<Map<String, dynamic>>())
          '${r['client_id']}': '${r['reason']}',
      };
      await db.transaction(() async {
        for (final l in batch) {
          // Only clear rows the user hasn't touched again while we were sending.
          final same = db.mealLogs.clientId.equals(l.clientId) & db.mealLogs.updatedAt.equals(l.updatedAt);
          if (l.deleted && !rejected.containsKey(l.clientId)) {
            await (db.delete(db.mealLogs)..where((_) => same)).go();
          } else {
            await (db.update(db.mealLogs)..where((_) => same)).write(
              MealLogsCompanion(dirty: const Value(false), syncError: Value(rejected[l.clientId])),
            );
          }
        }
      });
      pushed += batch.length - rejected.length;
      rejectedCount += rejected.length;
      if (res['targets_changed'] != null) targetsChanged = true;
      if (batch.length < 500) break;
    }
    if (targetsChanged) await refreshMe();
    return SyncResult(pushed: pushed, rejected: rejectedCount, targetsChanged: targetsChanged);
  }

  /// Pulls the server's view of [date] (e.g. entries made on another phone)
  /// and merges it. Local unsynced edits always win.
  Future<void> pullDay(String date) async {
    final res = await api.get('/day', {'date': date}) as Map<String, dynamic>;
    if (res['targets'] is Map) {
      final me = await db.readJson('me');
      if (me != null) await db.writeJson('me', {...me, 'targets': res['targets']});
    }
    final server = <String, Map<String, dynamic>>{};
    for (final slot in (res['by_slot'] as Map<String, dynamic>? ?? {}).values) {
      for (final item in ((slot as Map)['items'] as List).cast<Map<String, dynamic>>()) {
        final cid = item['client_id'];
        if (cid != null) server['$cid'] = item;
      }
    }

    final local = {
      for (final l in await (db.select(db.mealLogs)..where((t) => t.logDate.equals(date))).get()) l.clientId: l,
    };

    final names = <String, String>{};
    for (final item in server.values) {
      final fid = '${item['food_id'] ?? ''}';
      if (fid.isNotEmpty && !names.containsKey(fid) && local[item['client_id']] == null) {
        names[fid] = (await foodById(fid))?.name ?? 'Food';
      }
    }

    await db.transaction(() async {
      for (final e in server.entries) {
        final l = local[e.key];
        if (l != null && l.dirty) continue;
        final j = e.value;
        final fid = '${j['food_id'] ?? ''}';
        if (fid.isEmpty) continue; // food was deleted on the server
        await db
            .into(db.mealLogs)
            .insertOnConflictUpdate(
              MealLogsCompanion.insert(
                clientId: e.key,
                logDate: date,
                slotId: Value(asIdOrNull(j['slot_id'])),
                foodId: fid,
                foodName: l?.foodName ?? names[fid] ?? 'Food',
                unit: Value(j['unit'] as String?),
                qty: Value(j['qty'] == null ? null : asDouble(j['qty'])),
                grams: asDouble(j['grams']),
                kcal: asDouble(j['kcal']),
                protein: asDouble(j['protein_g']),
                carbs: asDouble(j['carbs_g']),
                fat: asDouble(j['fat_g']),
                updatedAt: '${j['client_updated_at'] ?? Ist.stamp()}',
                dirty: const Value(false),
              ),
            );
      }
      // Synced locally but gone on the server → deleted elsewhere.
      for (final l in local.values) {
        if (!l.dirty && !server.containsKey(l.clientId)) {
          await (db.delete(db.mealLogs)..where((t) => t.clientId.equals(l.clientId))).go();
        }
      }
    });
  }

  Future<void> clearLocal() => db.wipe();
}
