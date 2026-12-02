import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../core/clock.dart';
import '../core/nutrition.dart';
import 'api.dart';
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
  Repository(this.db, this.api);

  final AppDb db;
  final Api api;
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

  Future<void> addLog({
    required Food food,
    required String date,
    required String? slotId,
    required String unit,
    required double qty,
    required double grams,
  }) {
    final m = food.macrosFor(grams);
    return db
        .into(db.mealLogs)
        .insert(
          MealLogsCompanion.insert(
            clientId: _uuid.v4(),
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

  // ---------------- sync ----------------

  /// Pushes dirty rows to POST /sync. Concurrent calls share one run.
  Future<SyncResult> sync() => _inFlight ??= _sync().whenComplete(() => _inFlight = null);

  Future<SyncResult> _sync() async {
    var pushed = 0, rejectedCount = 0;
    var targetsChanged = false;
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
