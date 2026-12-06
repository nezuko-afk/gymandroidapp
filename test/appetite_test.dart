import 'package:bulkup/core/appetite.dart';
import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/providers.dart';
import 'package:bulkup/data/repository.dart';
import 'package:bulkup/features/today/gap_card.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

AFood food(String id, String name, double kcal100, List<AUnit> units, {bool liquid = false}) =>
    (id: id, name: name, liquid: liquid, kcal100: kcal100, units: units);

final ghee = food('1', 'Ghee', 900, [(unit: 'tsp', grams: 5), (unit: 'tbsp', grams: 14)]);
final almonds = food('2', 'Almonds', 580, [(unit: 'handful', grams: 30)]);
final peanut = food('3', 'Peanut butter', 590, [(unit: 'tbsp', grams: 16)]);
final milk = food('4', 'Full cream milk', 67, [(unit: 'glass', grams: 250)], liquid: true);
final shake = food('5', 'Banana milkshake', 90, [(unit: 'glass', grams: 300)], liquid: true);
final sugar = food('6', 'Sugar', 400, [(unit: 'tsp', grams: 4)]);
final oil = food('7', 'Cooking oil', 900, [(unit: 'tbsp', grams: 14)]);
final all = [ghee, almonds, peanut, milk, shake, sugar, oil];

void main() {
  group('portionFor', () {
    test('picks the portion closest to a ~180 kcal add-on', () {
      final p = portionFor(ghee, 1000)!;
      expect((p.unit, p.qty), ('tbsp', 1)); // 126 kcal vs 2 tbsp = 252
      expect(p.kcal, closeTo(126, 0.1));
      expect(p.grams, 14);
    });
    test('never exceeds what is left', () {
      expect(portionFor(almonds, 100), isNull); // one handful is 174 kcal
      expect(portionFor(almonds, 300)!.kcal, lessThanOrEqualTo(300));
    });
    test('null when nothing fits', () {
      expect(portionFor(milk, 100), isNull); // a glass is 167 kcal
      expect(portionFor(ghee, 50), isNull);
    });
  });

  group('suggest', () {
    test('nothing when little is left', () {
      expect(suggest(foods: all, left: 60), isEmpty);
    });
    test('skips sugar, oil, honey and jaggery', () {
      final names = suggest(foods: all, left: 900, max: 10).map((p) => p.name);
      expect(names, isNot(contains('Sugar')));
      expect(names, isNot(contains('Cooking oil')));
    });
    test('hungry or unknown: dense add-ons lead, one drink follows', () {
      final p = suggest(foods: all, left: 900);
      expect(p.length, 3);
      expect(p.map((x) => x.liquid), [false, false, true]);
    });
    test('not hungry (1–2): drinks lead', () {
      final p = suggest(foods: all, left: 900, hunger: 1);
      expect(p.map((x) => x.liquid), [true, true, false]);
      expect(suggest(foods: all, left: 900, hunger: 2).first.liquid, isTrue);
      expect(suggest(foods: all, left: 900, hunger: 3).first.liquid, isFalse);
    });
    test('what you already ate today goes last', () {
      final p = suggest(foods: [ghee, almonds, peanut], left: 900, max: 3, loggedToday: {'1', '2'});
      expect(p.first.name, 'Peanut butter');
      expect(p.last.foodId, anyOf('1', '2'));
    });
    test('same input, same answer', () {
      expect(
        suggest(foods: all, left: 700, hunger: 4).map((p) => p.name),
        suggest(foods: all.reversed.toList(), left: 700, hunger: 4).map((p) => p.name),
      );
    });
  });

  group('plateSplit', () {
    test('spreads over the meals still ahead', () {
      final s = plateSplit(left: 1200, slotsLeft: 3);
      expect((s.plates, s.perPlate, s.extra), (3, 400, 0));
    });
    test('adds small extra plates when meals would be too big', () {
      final s = plateSplit(left: 1800, slotsLeft: 2, comfortable: 500);
      expect(s.plates, 4);
      expect(s.perPlate, 450);
      expect(s.extra, 2);
    });
    test('late in the day: one plate', () {
      final s = plateSplit(left: 300, slotsLeft: 0);
      expect((s.plates, s.perPlate, s.extra), (1, 300, 1));
    });
  });

  test('comfortableMeal: default with little history, otherwise a bit above usual, clamped', () {
    expect(comfortableMeal(const []), 600);
    expect(comfortableMeal(const [500, 500, 500]), closeTo(575, 0.01));
    expect(comfortableMeal(const [100, 100, 100]), 400);
    expect(comfortableMeal(const [2000, 2000, 2000]), 800);
  });

  test('suggestion foods: the server list lands in the phone and reads back as dense or liquid only', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final server = FakeServer()
      ..on(
        'GET /foods/suggest',
        (_) => {
          'foods': [
            {...foodJson(id: '9', name: 'Ghee'), 'is_dense': 'true'},
            {...foodJson(id: '10', name: 'Sweet lassi'), 'is_liquid': 'true'},
          ],
        },
      );
    final repo = Repository(db, server.api());
    await repo.refreshSuggestionFoods();
    await repo.searchLocal('dal'); // unrelated; just touching the db
    await db
        .into(db.foods)
        .insertOnConflictUpdate(
          FoodsCompanion.insert(
            id: '11',
            name: 'Plain dal',
            kcal100: 100,
            protein100: 5,
            carbs100: 10,
            fat100: 1,
            isDense: const Value(false),
            isLiquid: const Value(false),
            unitsJson: const Value('[]'),
          ),
        );
    final got = await db.watchSuggestionFoods().first;
    expect(got.map((f) => f.name).toList()..sort(), ['Ghee', 'Sweet lassi']);
  });

  test('addLog returns the client id so it can be undone', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final repo = Repository(db, FakeServer().api());
    await repo.refreshSuggestionFoods().catchError((_) {});
    final f = await db
        .into(db.foods)
        .insertReturning(
          FoodsCompanion.insert(
            id: '1',
            name: 'Ghee',
            kcal100: 900,
            protein100: 0,
            carbs100: 0,
            fat100: 100,
            unitsJson: const Value('[]'),
          ),
        );
    final id = await repo.addLog(food: f, date: '2030-01-01', slotId: '1', unit: 'tbsp', qty: 1, grams: 14);
    expect((await db.select(db.mealLogs).get()).single.clientId, id);
    await repo.deleteLog(id);
    expect((await db.select(db.mealLogs).get()).where((l) => !l.deleted), isEmpty);
  });

  testWidgets('Close the gap card: hunger changes the suggestions, Add logs it, Undo removes it', (tester) async {
    final db = memoryDb();
    Future<void> food(String id, String name, double k, String units, {bool dense = false, bool liquid = false}) => db
        .into(db.foods)
        .insertOnConflictUpdate(
          FoodsCompanion.insert(
            id: id,
            name: name,
            kcal100: k,
            protein100: 1,
            carbs100: 1,
            fat100: 1,
            isDense: Value(dense),
            isLiquid: Value(liquid),
            unitsJson: Value(units),
          ),
        );
    await tester.runAsync(() async {
      await food('1', 'Ghee', 900, '[{"unit":"tbsp","grams":14}]', dense: true);
      await food('2', 'Peanut butter', 590, '[{"unit":"tbsp","grams":16}]', dense: true);
      await food('4', 'Full cream milk', 67, '[{"unit":"glass","grams":250}]', liquid: true);
    });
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
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: GapCard(date: '2030-01-07', left: 900, slots: [], slotId: '1'),
            ),
          ),
        ),
      ),
    );
    await settle();
    expect(find.text('Close the gap'), findsOneWidget);
    expect(find.textContaining('900 kcal left'), findsOneWidget);
    expect(find.textContaining('no meals left today'), findsOneWidget, reason: 'no slots ahead');
    expect(find.text('Easy extras to add'), findsOneWidget);
    expect(find.textContaining('Full cream milk'), findsOneWidget, reason: 'one drink after two dense add-ons');

    await tester.tap(find.byKey(const Key('hunger-1')));
    await settle();
    expect(find.text('Easy to drink or sip'), findsOneWidget);
    expect(container.read(hungerProvider), 1);

    await tester.tap(find.byKey(const Key('gap-add-Full cream milk')));
    await settle();
    var logs = await tester.runAsync(() => db.select(db.mealLogs).get());
    expect(logs!.single.foodName, 'Full cream milk');
    expect((logs.single.slotId, logs.single.logDate, logs.single.grams), ('1', '2030-01-07', 250));
    expect(find.text('Added 1 glass Full cream milk'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settle();
    logs = await tester.runAsync(() => db.select(db.mealLogs).get());
    expect(logs!.where((l) => !l.deleted), isEmpty);
  });

  testWidgets('Close the gap card hides when almost nothing is left', (tester) async {
    final db = memoryDb();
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
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(
            body: GapCard(date: '2030-01-07', left: 100, slots: [], slotId: '1'),
          ),
        ),
      ),
    );
    expect(find.text('Close the gap'), findsNothing);
  });
}
