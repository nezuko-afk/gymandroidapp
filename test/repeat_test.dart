import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/repository.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late AppDb db;
  late Repository repo;
  setUp(() {
    db = memoryDb();
    repo = Repository(db, FakeServer().api());
  });
  tearDown(() => db.close());

  Future<void> meal(String id, String date, String? slot, String food, {bool deleted = false}) => db
      .into(db.mealLogs)
      .insert(
        MealLogsCompanion.insert(
          clientId: id,
          logDate: date,
          slotId: Value(slot),
          foodId: id,
          foodName: food,
          unit: const Value('katori'),
          qty: const Value(2),
          grams: 300,
          kcal: 350,
          protein: 20,
          carbs: 40,
          fat: 5,
          updatedAt: '2030-01-01 00:00:00',
          dirty: const Value(false),
          deleted: Value(deleted),
        ),
      );

  test('copies the most recent earlier day for that slot, as new unsynced entries', () async {
    await meal('a', '2030-01-05', '1', 'Old oats');
    await meal('b', '2030-01-06', '1', 'Toor dal');
    await meal('c', '2030-01-06', '1', 'Rice');
    await meal('d', '2030-01-06', '2', 'Other slot');
    await meal('e', '2030-01-06', '1', 'Removed', deleted: true);
    await meal('f', '2030-01-08', '1', 'Later day');

    expect(await db.watchRepeatSource('2030-01-07', '1').first, '2030-01-06');
    final r = (await repo.repeatSlot(date: '2030-01-07', slotId: '1'))!;
    expect(r.from, '2030-01-06');
    expect(r.ids.length, 2);

    final today = await (db.select(db.mealLogs)..where((t) => t.logDate.equals('2030-01-07'))).get();
    expect(today.map((l) => l.foodName).toList()..sort(), ['Rice', 'Toor dal']);
    expect(today.every((l) => l.dirty && l.slotId == '1' && l.kcal == 350 && l.qty == 2), isTrue);
    expect(today.map((l) => l.clientId).toSet(), r.ids.toSet(), reason: 'fresh ids, originals untouched');
    expect((await (db.select(db.mealLogs)..where((t) => t.logDate.equals('2030-01-06'))).get()).length, 4);
  });

  test('nothing to copy returns null and writes nothing', () async {
    await meal('a', '2030-01-08', '1', 'Future');
    expect(await repo.repeatSlot(date: '2030-01-07', slotId: '1'), isNull);
    expect(await db.watchRepeatSource('2030-01-07', '1').first, isNull);
    expect((await db.select(db.mealLogs).get()).length, 1);
  });

  test('undo (soft delete) hides the copied entries', () async {
    await meal('a', '2030-01-06', '1', 'Toor dal');
    final r = (await repo.repeatSlot(date: '2030-01-07', slotId: '1'))!;
    for (final id in r.ids) {
      await repo.deleteLog(id);
    }
    final visible = await (db.select(
      db.mealLogs,
    )..where((t) => t.logDate.equals('2030-01-07') & t.deleted.equals(false))).get();
    expect(visible, isEmpty);
  });
}
