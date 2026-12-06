import 'package:bulkup/core/templates.dart';
import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/providers.dart';
import 'package:bulkup/data/repository.dart';
import 'package:bulkup/features/today/meals_sheet.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Future<MealLog> addMeal(
  AppDb db,
  String id,
  String food,
  double kcal, {
  String slot = '1',
  String date = '2030-01-06',
}) async {
  await db
      .into(db.mealLogs)
      .insert(
        MealLogsCompanion.insert(
          clientId: id,
          logDate: date,
          slotId: Value(slot),
          foodId: 'f-$id',
          foodName: food,
          unit: const Value('katori'),
          qty: const Value(1.5),
          grams: 225,
          kcal: kcal,
          protein: 12,
          carbs: 30,
          fat: 4,
          updatedAt: '2030-01-01 00:00:00',
          dirty: const Value(false),
        ),
      );
  return (db.select(db.mealLogs)..where((t) => t.clientId.equals(id))).getSingle();
}

void main() {
  group('repository', () {
    late AppDb db;
    late Repository repo;
    setUp(() {
      db = memoryDb();
      repo = Repository(db, FakeServer().api());
    });
    tearDown(() => db.close());

    test(
      'save a slot as a meal, then add it to another day: same foods and portions, fresh unsynced entries',
      () async {
        final a = await addMeal(db, 'a', 'Toor dal', 175);
        final b = await addMeal(db, 'b', 'Rice', 260);
        await repo.saveTemplate('  My usual lunch ', [a, b]);

        final t = (await repo.watchTemplates().first).single;
        expect(t.name, 'My usual lunch', reason: 'name is trimmed');
        expect(decodeItems(t.itemsJson).map((i) => i.foodName), ['Toor dal', 'Rice']);

        final ids = await repo.applyTemplate(t, date: '2030-01-09', slotId: '2');
        expect(ids.length, 2);
        final rows = await (db.select(db.mealLogs)..where((r) => r.logDate.equals('2030-01-09'))).get();
        expect(rows.map((r) => r.foodName).toList()..sort(), ['Rice', 'Toor dal']);
        expect(
          rows.every((r) => r.dirty && r.slotId == '2' && r.qty == 1.5 && r.unit == 'katori' && r.grams == 225),
          isTrue,
        );
        expect(rows.map((r) => r.kcal).toList()..sort(), [175, 260]);
        expect(rows.map((r) => r.clientId).toSet(), ids.toSet());
      },
    );

    test('delete and restore a saved meal', () async {
      final a = await addMeal(db, 'a', 'Toor dal', 175);
      await repo.saveTemplate('Lunch', [a]);
      final t = (await repo.watchTemplates().first).single;
      await repo.deleteTemplate(t.id);
      expect(await repo.watchTemplates().first, isEmpty);
      await repo.restoreTemplate(t);
      expect((await repo.watchTemplates().first).single.name, 'Lunch');
    });

    test('newest saved meal comes first', () async {
      final a = await addMeal(db, 'a', 'Oats', 300);
      await repo.saveTemplate('First', [a]);
      await db
          .into(db.mealTemplates)
          .insert(
            MealTemplatesCompanion.insert(id: 'z', name: 'Second', itemsJson: '[]', createdAt: '2099-01-01 00:00:00'),
          );
      expect((await repo.watchTemplates().first).map((t) => t.name), ['Second', 'First']);
    });
  });

  testWidgets('My meals sheet: name and save a slot, then add it with one tap and undo', (tester) async {
    final db = memoryDb();
    final a = await tester.runAsync(() => addMeal(db, 'a', 'Toor dal', 175, date: '2030-01-06'));
    final container = ProviderContainer(
      overrides: [
        onlineEventsProvider.overrideWithValue(const Stream.empty()),
        dbProvider.overrideWithValue(db),
        apiProvider.overrideWithValue(FakeServer().api()),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await tester.runAsync(db.close);
    });

    Future<void> settle() async {
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await tester.pumpAndSettle();
      }
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (c) => TextButton(
                onPressed: () => showMealsSheet(c, date: '2030-01-07', slotId: '1', slotName: 'Lunch', items: [a!]),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle();
    expect(find.textContaining('Log a meal, then save'), findsNothing);
    expect(find.text('Nothing saved yet. Save this meal to reuse it.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('new-template')));
    await settle();
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('save-template'))).onPressed,
      isNull,
      reason: 'needs a name',
    );
    await tester.enterText(find.byKey(const Key('template-name')), 'Dal lunch');
    await tester.pump();
    await tester.tap(find.byKey(const Key('save-template')));
    await settle();
    expect(find.byKey(const Key('meal-Dal lunch')), findsOneWidget);
    expect(find.textContaining('1 item · 175 kcal'), findsOneWidget);

    await tester.tap(find.byKey(const Key('meal-Dal lunch')));
    await settle();
    final added = await tester.runAsync(
      () => (db.select(db.mealLogs)..where((r) => r.logDate.equals('2030-01-07') & r.deleted.equals(false))).get(),
    );
    expect(added!.single.foodName, 'Toor dal');
    expect(find.textContaining('Added Dal lunch'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settle();
    final after = await tester.runAsync(
      () => (db.select(db.mealLogs)..where((r) => r.logDate.equals('2030-01-07') & r.deleted.equals(false))).get(),
    );
    expect(after, isEmpty);
  });
}
