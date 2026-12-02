import 'package:bulkup/core/clock.dart';
import 'package:bulkup/data/api.dart';
import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late AppDb db;
  late FakeServer server;
  late Repository repo;

  setUp(() {
    db = memoryDb();
    server = FakeServer();
    repo = Repository(db, server.api());
  });
  tearDown(() => db.close());

  Future<Food> cachedDal() async {
    server.on(
      'GET /foods',
      (_) => {
        'foods': [foodJson()],
      },
    );
    return (await repo.searchRemote('dal')).single;
  }

  test('search caches foods for offline use, with units', () async {
    final dal = await cachedDal();
    expect(dal.units.single.unit, 'katori');
    expect(dal.units.single.grams, 150);
    expect(server.requests.single.headers['Authorization'], 'Zoho-oauthtoken test-token');

    final local = await repo.searchLocal('arhar'); // matches name_local
    expect(local.single.id, '101');
  });

  test('addLog stores computed macros and is pending', () async {
    final dal = await cachedDal();
    await repo.addLog(food: dal, date: '2026-12-02', slotId: '2', unit: 'katori', qty: 1, grams: 150);
    final logs = await db.pending();
    expect(logs, hasLength(1));
    expect(logs.single.kcal, 174.0);
    expect(logs.single.protein, 10.2);
    expect(logs.single.dirty, isTrue);
  });

  test('sync pushes the backend contract and clears dirty rows', () async {
    final dal = await cachedDal();
    await repo.addLog(food: dal, date: '2026-12-02', slotId: '2', unit: 'katori', qty: 1, grams: 150);
    final cid = (await db.pending()).single.clientId;
    server.on(
      'POST /sync',
      (_) => {
        'mapped': {cid: '9001'},
        'rejected': [],
        'targets_changed': null,
      },
    );

    final r = await repo.sync();

    expect(r.pushed, 1);
    final item = (server.lastBody('/sync')['meal_logs'] as List).single as Map;
    expect(item['client_id'], cid);
    expect(item['food_id'], '101');
    expect(item['slot_id'], '2');
    expect(item['grams'], 150);
    expect(item['client_updated_at'], matches(RegExp(r'^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$')));
    expect(item.containsKey('deleted'), isFalse);
    expect(await db.pending(), isEmpty);
  });

  test('rejected rows stop retrying and show the reason', () async {
    final dal = await cachedDal();
    await repo.addLog(food: dal, date: '2026-12-02', slotId: null, unit: 'g', qty: 100, grams: 100);
    final cid = (await db.pending()).single.clientId;
    server.on(
      'POST /sync',
      (_) => {
        'mapped': {},
        'rejected': [
          {'client_id': cid, 'reason': 'unknown food_id'},
        ],
        'targets_changed': null,
      },
    );

    final r = await repo.sync();
    expect(r.rejected, 1);
    final row = (await db.select(db.mealLogs).get()).single;
    expect(row.dirty, isFalse);
    expect(row.syncError, 'unknown food_id');
  });

  test('deletes are sent, then removed locally', () async {
    final dal = await cachedDal();
    await repo.addLog(food: dal, date: '2026-12-02', slotId: '1', unit: 'katori', qty: 1, grams: 150);
    final cid = (await db.pending()).single.clientId;
    await repo.deleteLog(cid);
    server.on('POST /sync', (_) => {'mapped': {}, 'rejected': [], 'targets_changed': null});

    await repo.sync();
    expect((server.lastBody('/sync')['meal_logs'] as List).single['deleted'], isTrue);
    expect(await db.select(db.mealLogs).get(), isEmpty);
  });

  test('an edit made while a sync is in flight stays pending', () async {
    final dal = await cachedDal();
    await repo.addLog(food: dal, date: '2026-12-02', slotId: '1', unit: 'katori', qty: 1, grams: 150);
    final log = (await db.pending()).single;
    server.on('POST /sync', (_) async {
      // Simulate the user editing the row mid-request.
      await (db.update(db.mealLogs)..where((t) => t.clientId.equals(log.clientId))).write(
        const MealLogsCompanion(updatedAt: Value('2099-01-01 00:00:00')),
      );
      return {'mapped': {}, 'rejected': [], 'targets_changed': null};
    });
    await repo.sync();
    expect((await db.select(db.mealLogs).get()).single.dirty, isTrue);
  });

  test('offline sync throws and keeps entries', () async {
    final dal = await cachedDal();
    await repo.addLog(food: dal, date: '2026-12-02', slotId: '1', unit: 'katori', qty: 1, grams: 150);
    server.offline = true;
    await expectLater(repo.sync(), throwsA(isA<ApiException>().having((e) => e.isOffline, 'offline', true)));
    expect(await db.pending(), hasLength(1));
  });

  test('targets_changed refreshes /me', () async {
    final dal = await cachedDal();
    await repo.addLog(food: dal, date: '2026-12-02', slotId: '1', unit: 'katori', qty: 1, grams: 150);
    server.on(
      'POST /sync',
      (_) => {
        'mapped': {},
        'rejected': [],
        'targets_changed': {'kcal': 2880},
      },
    );
    server.on('GET /me', (_) => mePayload());
    final r = await repo.sync();
    expect(r.targetsChanged, isTrue);
    expect((await db.readJson('me'))!['targets']['kcal'], '2730');
    expect((await db.select(db.slots).get()), hasLength(3));
  });

  test('pullDay merges server rows, keeps local edits, drops deletions', () async {
    final dal = await cachedDal();
    const date = '2026-12-02';
    // A local unsynced entry and a local synced one that the server no longer has.
    await repo.addLog(food: dal, date: date, slotId: '1', unit: 'katori', qty: 1, grams: 150);
    final dirtyId = (await db.pending()).single.clientId;
    await db
        .into(db.mealLogs)
        .insert(
          MealLogsCompanion.insert(
            clientId: 'gone-elsewhere',
            logDate: date,
            foodId: '101',
            foodName: 'Toor dal',
            grams: 100,
            kcal: 116,
            protein: 6.8,
            carbs: 18,
            fat: 1.2,
            updatedAt: Ist.stamp(),
            dirty: const Value(false),
          ),
        );

    server.on(
      'GET /day',
      (_) => {
        'date': date,
        'targets': {'kcal': 2730, 'protein_g': 128, 'carbs_g': 384, 'fat_g': 76},
        'by_slot': {
          '2': {
            'kcal': 232,
            'items': [
              {
                'client_id': 'from-other-phone',
                'slot_id': '2',
                'food_id': '101',
                'unit': 'katori',
                'qty': '2.00',
                'grams': '300.00',
                'kcal': '348.00',
                'protein_g': '20.40',
                'carbs_g': '54.00',
                'fat_g': '3.60',
                'client_updated_at': '2026-12-02 13:40:00',
              },
              {
                'client_id': dirtyId, // server has an older copy
                'slot_id': '2',
                'food_id': '101',
                'grams': '999.00',
                'kcal': '1.00',
                'protein_g': '0',
                'carbs_g': '0',
                'fat_g': '0',
              },
            ],
          },
        },
      },
    );

    await repo.pullDay(date);
    final rows = {for (final r in await db.select(db.mealLogs).get()) r.clientId: r};

    expect(rows.keys, unorderedEquals(['from-other-phone', dirtyId]));
    expect(rows['from-other-phone']!.foodName, 'Toor dal (cooked)');
    expect(rows['from-other-phone']!.kcal, 348);
    expect(rows['from-other-phone']!.dirty, isFalse);
    expect(rows[dirtyId]!.grams, 150, reason: 'local unsynced edit wins');
  });

  test('refreshMe returns false on 404 (needs onboarding)', () async {
    expect(await repo.refreshMe(), isFalse);
  });
}
