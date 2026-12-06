// Renders store-style screenshots into docs/screenshots/ with the real font.
// Run on demand:  SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens
@Tags(['screenshots'])
library;

import 'dart:io';

import 'package:bulkup/app.dart';
import 'package:bulkup/core/clock.dart';
import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'screens_test.dart' show settle, tapOn;

final _enabled = Platform.environment.containsKey('SCREENSHOTS');

Future<void> _loadFonts() async {
  final jakarta = FontLoader('PlusJakartaSans');
  for (final w in [400, 500, 600, 700, 800]) {
    jakarta.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$w.ttf'));
  }
  await jakarta.load();
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
  final iconFile = File('$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  final icons = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(iconFile.readAsBytesSync())));
  await icons.load();
}

Food _food(
  String id,
  String name,
  double kcal,
  double p,
  double c,
  double f,
  List<(String, double)> units, {
  String? local,
  bool dense = false,
}) => Food(
  id: id,
  name: name,
  nameLocal: local,
  category: null,
  kcal100: kcal,
  protein100: p,
  carbs100: c,
  fat100: f,
  isDense: dense,
  isLiquid: false,
  unitsJson: '[${units.map((u) => '{"unit":"${u.$1}","grams":${u.$2}}').join(',')}]',
);

Future<void> _seed(AppDb db) async {
  final foods = [
    _food('1', 'Poha', 180, 3.5, 33, 4, [('plate', 200)]),
    _food('2', 'Boiled egg', 155, 13, 1.1, 11, [('egg', 50)], local: 'Anda'),
    _food('3', 'Toor dal (cooked)', 116, 6.8, 18, 1.2, [('katori', 150)], local: 'Arhar dal'),
    _food('4', 'Chapati', 297, 9.8, 50, 7.4, [('roti', 40)], local: 'Roti'),
    _food('5', 'Chicken curry', 165, 15, 5, 9, [('katori', 180)]),
    _food('6', 'Peanut butter', 588, 25, 20, 50, [('tbsp', 16)], dense: true),
    _food('7', 'Banana', 89, 1.1, 23, 0.3, [('medium', 118)], local: 'Kela'),
  ];
  await db.batch((b) => b.insertAll(db.foods, foods));
  final today = Ist.today();
  var n = 0;
  Future<void> log(String slot, Food f, String unit, double qty) async {
    final grams =
        qty *
        (unit == 'g'
            ? 1
            : (f.unitsJson.contains(unit)
                  ? double.parse(RegExp('"$unit","grams":([0-9.]+)').firstMatch(f.unitsJson)!.group(1)!)
                  : 1));
    final r = grams / 100;
    await db
        .into(db.mealLogs)
        .insert(
          MealLogsCompanion.insert(
            clientId: 'seed-${n++}',
            logDate: today,
            slotId: Value(slot),
            foodId: f.id,
            foodName: f.name,
            unit: Value(unit),
            qty: Value(qty),
            grams: grams,
            kcal: (f.kcal100 * r * 10).round() / 10,
            protein: (f.protein100 * r * 10).round() / 10,
            carbs: (f.carbs100 * r * 10).round() / 10,
            fat: (f.fat100 * r * 10).round() / 10,
            updatedAt: '$today 0${n % 10}:00:00',
            dirty: Value(n == 5), // one entry waiting to sync
          ),
        );
  }

  await log('1', foods[0], 'plate', 1);
  await log('1', foods[1], 'egg', 3);
  await log('2', foods[6], 'medium', 1);
  await log('2', foods[5], 'tbsp', 2);
  await log('3', foods[2], 'katori', 1);
  await log('3', foods[3], 'roti', 3);
  await log('3', foods[4], 'katori', 1);
  // earlier days this week, so the week strip shows olive "done" days
  final monday = Ist.weekStart(Ist.now());
  for (var i = 0; i < 7; i++) {
    final d = Ist.date(monday.add(Duration(days: i)));
    if (d.compareTo(today) >= 0) break;
    await db
        .into(db.mealLogs)
        .insert(
          MealLogsCompanion.insert(
            clientId: 'past-$i',
            logDate: d,
            foodId: '1',
            foodName: 'Poha',
            grams: 200,
            kcal: 360,
            protein: 7,
            carbs: 66,
            fat: 8,
            updatedAt: '$d 08:00:00',
            dirty: const Value(false),
          ),
        );
  }
}

Map<String, dynamic> _me() => {
  ...mePayload(),
  'meal_slots': [
    for (final (i, (name, t)) in [
      ('Breakfast', '08:00'),
      ('Mid-morning', '11:00'),
      ('Lunch', '13:30'),
      ('Evening snack', '17:00'),
      ('Post-workout', '19:30'),
      ('Dinner', '21:30'),
    ].indexed)
      {'ROWID': '${i + 1}', 'name': name, 'time_hhmm': t, 'sort_order': '${i + 1}'},
  ],
};

void main() {
  testWidgets('screenshots', skip: !_enabled, (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1170, 2532); // 390x844 @3x
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = memoryDb();
    final server = FakeServer()
      ..on('GET /me', (_) => _me())
      ..on(
        'GET /foods',
        (_) => {
          'foods': [foodJson(), foodJson(id: '103', name: 'Moong dal (cooked)')..['name_local'] = 'Mung dal'],
        },
      )
      ..on(
        'POST /onboarding',
        (_) => {
          ..._me(),
          'calc': {'bmr': 1650, 'tdee': 2430},
        },
      )
      ..on('POST /sync', (_) => {'mapped': {}, 'rejected': [], 'targets_changed': null})
      // Echo the phone's rows back, as the real server would after a sync.
      ..on('GET /day', (req) async {
        final date = req.url.queryParameters['date']!;
        final rows = await (db.select(db.mealLogs)..where((t) => t.logDate.equals(date))).get();
        return {
          'date': date,
          'by_slot': {
            'all': {
              'items': [
                for (final r in rows.where((r) => !r.deleted))
                  {
                    'client_id': r.clientId,
                    'slot_id': r.slotId,
                    'food_id': r.foodId,
                    'unit': r.unit,
                    'qty': r.qty,
                    'grams': r.grams,
                    'kcal': r.kcal,
                    'protein_g': r.protein,
                    'carbs_g': r.carbs,
                    'fat_g': r.fat,
                    'client_updated_at': r.updatedAt,
                  },
              ],
            },
          },
        };
      });
    final auth = FakeAuth(signedIn: false);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWithValue(auth),
          onlineEventsProvider.overrideWithValue(const Stream.empty()),
          dbProvider.overrideWithValue(db),
          reminderNotifierProvider.overrideWithValue(FakeNotifier()),
          apiProvider.overrideWithValue(server.api()),
        ],
        child: const BulkUpApp(),
      ),
    );
    await settle(tester);
    await expectLater(find.byType(BulkUpApp), matchesGoldenFile('../docs/screenshots/1-sign-in.png'));

    // Onboarding (server says no profile yet)
    server.routes.remove('GET /me');
    await tapOn(tester, find.text('Sign in'));
    await tapOn(tester, find.text('Select date'));
    await tapOn(tester, find.text('OK'));
    await tapOn(tester, find.text('Continue'));
    await tester.enterText(find.byKey(const Key('height')), '180');
    await tester.enterText(find.byKey(const Key('weight')), '64');
    await tapOn(tester, find.text('Continue'));
    await expectLater(find.byType(BulkUpApp), matchesGoldenFile('../docs/screenshots/2-onboarding.png'));
    await tapOn(tester, find.text('Continue'));
    await tapOn(tester, find.text('Calculate my targets'));
    await expectLater(find.byType(BulkUpApp), matchesGoldenFile('../docs/screenshots/3-targets.png'));

    final seeding = _seed(db);
    await settle(tester);
    await seeding;
    await tapOn(tester, find.text('Start logging'));
    await expectLater(find.byType(BulkUpApp), matchesGoldenFile('../docs/screenshots/4-today.png'));

    await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -700));
    await settle(tester);
    await expectLater(find.byType(BulkUpApp), matchesGoldenFile('../docs/screenshots/5-today-meals.png'));

    await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, 3000));
    await settle(tester);
    await tapOn(tester, find.byTooltip('Log food'));
    await tester.enterText(find.byType(TextField).last, 'dal');
    await tester.pump(const Duration(milliseconds: 400));
    await settle(tester);
    await expectLater(find.byType(BulkUpApp), matchesGoldenFile('../docs/screenshots/6-search.png'));
    await tapOn(tester, find.text('Toor dal (cooked)').last);
    await tapOn(tester, find.text('Lunch').last);
    await expectLater(find.byType(BulkUpApp), matchesGoldenFile('../docs/screenshots/7-portion.png'));
    await tapOn(tester, find.textContaining('Add to log'));

    await tapOn(tester, find.text('Profile').last);
    await expectLater(find.byType(BulkUpApp), matchesGoldenFile('../docs/screenshots/8-profile.png'));

    // Smallest phone, large text
    tester.view.physicalSize = const Size(640, 1136); // 320x568 @2x
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tapOn(tester, find.text('Today').last);
    await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, 2000));
    await settle(tester);
    await expectLater(find.byType(BulkUpApp), matchesGoldenFile('../docs/screenshots/9-small-phone-large-text.png'));

    // Tablet
    tester.view.physicalSize = const Size(1600, 2560); // 800x1280 @2x
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    await settle(tester);
    await expectLater(find.byType(BulkUpApp), matchesGoldenFile('../docs/screenshots/10-tablet.png'));

    await tester.pumpWidget(const SizedBox());
    final closing = db.close();
    await settle(tester);
    await closing;
  });
}
