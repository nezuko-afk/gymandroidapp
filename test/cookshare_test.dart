import 'package:bulkup/core/cookshare.dart';
import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/providers.dart';
import 'package:bulkup/data/repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

import 'package:bulkup/features/today/cook_share_sheet.dart';

void main() {
  const lunch = MenuSlot(
    name: 'Lunch',
    timeHhmm: '13:30',
    lines: [
      MenuLine(name: 'Roti (whole wheat, plain)', local: 'Chapati', unit: 'piece', qty: 3),
      MenuLine(name: 'Toor dal (cooked)', local: 'Arhar dal', unit: 'katori', qty: 1.5),
      MenuLine(name: 'Curd', unit: null, qty: null),
    ],
  );
  const dinner = MenuSlot(
    name: 'Dinner',
    timeHhmm: '21:30',
    lines: [MenuLine(name: 'Milk', unit: 'glass', qty: 0.5)],
  );
  const empty = MenuSlot(name: 'Breakfast', lines: []);

  test('English menu: slots with times, items with portions, nothing else', () {
    final t = cookMenu(lang: CookLang.en, dateLabel: 'Mon 7 Dec', slots: [empty, lunch, dinner]);
    expect(
      t,
      "*Tomorrow's menu · Mon 7 Dec*\n\n*Lunch* (1:30 PM)\n"
      '• Roti (whole wheat, plain) — 3 piece\n• Toor dal (cooked) — 1½ katori\n• Curd\n\n'
      '*Dinner* (9:30 PM)\n• Milk — ½ glass',
    );
    expect(t, isNot(contains('Breakfast')), reason: 'empty slots are left out');
  });

  test('Hindi and Marathi: headings, units and local food names', () {
    final hi = cookMenu(lang: CookLang.hi, dateLabel: 'Mon 7 Dec', slots: [lunch, dinner]);
    expect(hi, contains('*कल का मेन्यू · Mon 7 Dec*'));
    expect(hi, contains('*दोपहर का खाना* (1:30 PM)'));
    expect(hi, contains('• Chapati — 3 पीस'));
    expect(hi, contains('• Arhar dal — 1½ कटोरी'));
    expect(hi, contains('• Curd'), reason: 'no local name: falls back to the English name');
    final mr = cookMenu(lang: CookLang.mr, dateLabel: 'Mon 7 Dec', slots: [lunch, dinner]);
    expect(mr, contains('*उद्याचा मेनू · Mon 7 Dec*'));
    expect(mr, contains('*दुपारचे जेवण*'));
    expect(mr, contains('*रात्रीचे जेवण*'));
    expect(mr, contains('• Arhar dal — 1½ वाटी'));
    expect(mr, contains('• Chapati — 3 नग'));
    expect(mr, contains('• Milk — ½ ग्लास'));
  });

  test('unknown slot or unit names stay as they are', () {
    expect(slotTitle('Pre-bed', CookLang.hi), 'Pre-bed');
    expect(unitTitle('bowl', CookLang.mr), 'bowl');
  });

  test('qtyText', () {
    expect(<double>[0.25, 0.5, 1.75, 2, 2.3, 2.999].map(qtyText).toList(), ['¼', '½', '1¾', '2', '2.3', '3']);
  });

  test('usualMenu: each slot uses its latest day with food before the date, skipping deleted', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final repo = Repository(db, FakeServer().api());
    await db
        .into(db.foods)
        .insert(
          FoodsCompanion.insert(
            id: 'f1',
            name: 'Toor dal (cooked)',
            nameLocal: const Value('Arhar dal'),
            kcal100: 116,
            protein100: 6,
            carbs100: 18,
            fat100: 1,
            unitsJson: const Value('[]'),
          ),
        );
    Future<void> log(String id, String date, String slot, String food, {bool deleted = false}) => db
        .into(db.mealLogs)
        .insert(
          MealLogsCompanion.insert(
            clientId: id,
            logDate: date,
            slotId: Value(slot),
            foodId: 'f1',
            foodName: food,
            unit: const Value('katori'),
            qty: const Value(2),
            grams: 300,
            kcal: 300,
            protein: 10,
            carbs: 40,
            fat: 5,
            updatedAt: '2030-01-01 00:00:00',
            deleted: Value(deleted),
          ),
        );
    await log('a', '2030-01-05', '1', 'Old');
    await log('b', '2030-01-06', '1', 'Toor dal (cooked)');
    await log('c', '2030-01-06', '1', 'Gone', deleted: true);
    await log('d', '2030-01-09', '1', 'Future');
    const slots = [
      Slot(id: '1', name: 'Lunch', timeHhmm: '13:30', sortOrder: 0),
      Slot(id: '2', name: 'Dinner', timeHhmm: '21:30', sortOrder: 1),
    ];
    final m = await repo.usualMenu(slots, '2030-01-07');
    expect(m.length, 1, reason: 'Dinner has nothing logged');
    expect(m.single.name, 'Lunch');
    expect(m.single.lines.map((l) => (l.name, l.local, l.unit, l.qty)).toList(), [
      ('Toor dal (cooked)', 'Arhar dal', 'katori', 2.0),
    ]);
  });

  testWidgets('share sheet: pick a language, see the menu, share it', (tester) async {
    final db = memoryDb();
    await tester.runAsync(() async {
      await db
          .into(db.mealLogs)
          .insert(
            MealLogsCompanion.insert(
              clientId: 'a',
              logDate: '2020-01-01',
              slotId: const Value('1'),
              foodId: 'x',
              foodName: 'Poha',
              unit: const Value('plate'),
              qty: const Value(1),
              grams: 200,
              kcal: 300,
              protein: 8,
              carbs: 50,
              fat: 6,
              updatedAt: '2020-01-01 00:00:00',
            ),
          );
    });
    final shared = <String>[];
    final container = ProviderContainer(
      overrides: [
        onlineEventsProvider.overrideWithValue(const Stream.empty()),
        dbProvider.overrideWithValue(db),
        apiProvider.overrideWithValue(FakeServer().api()),
        shareTextProvider.overrideWithValue((t) async => shared.add(t)),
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
                onPressed: () =>
                    showCookShareSheet(c, const [Slot(id: '1', name: 'Breakfast', timeHhmm: '08:00', sortOrder: 0)]),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle();
    expect(find.textContaining('Tomorrow\'s menu'), findsWidgets);
    expect(find.textContaining('Poha — 1 plate'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lang-mr')));
    await settle();
    expect(find.textContaining('उद्याचा मेनू'), findsOneWidget);
    expect(find.textContaining('Poha — 1 प्लेट'), findsOneWidget);

    await tester.tap(find.byKey(const Key('share-menu')));
    await settle();
    expect(shared.single, contains('*नाश्ता* (8:00 AM)'));
    expect(find.text('Share with the cook'), findsNothing, reason: 'sheet closes after sharing');
  });

  testWidgets('share sheet with nothing logged says so and cannot share', (tester) async {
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
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (c) => TextButton(onPressed: () => showCookShareSheet(c, const []), child: const Text('open')),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('Log a few meals first'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const Key('share-menu'))).onPressed, isNull);
  });
}
