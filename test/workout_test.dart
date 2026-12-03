import 'dart:convert';

import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Map<String, dynamic> exJson(String id, String name, String group) => {
  'ROWID': id,
  'name': name,
  'muscle_group': group,
  'equipment': 'dumbbell',
  'is_custom': 'false',
};

void main() {
  late AppDb db;
  late FakeServer server;
  late Repository repo;

  setUp(() {
    db = memoryDb();
    server = FakeServer()
      ..on(
        'GET /exercises',
        (_) => {
          'exercises': [exJson('11', 'Hammer curl', 'biceps'), exJson('12', 'Goblet squat', 'legs')],
        },
      )
      ..on('POST /sync', (_) => {'mapped': {}, 'rejected': [], 'targets_changed': null});
    repo = Repository(db, server.api());
  });
  tearDown(() => db.close());

  test('exercise catalogue is fetched once, then served offline', () async {
    expect((await repo.exercises()).map((e) => e.name), ['Goblet squat', 'Hammer curl']);
    server.offline = true;
    expect((await repo.exercises()).length, 2);
    expect(server.requests.where((r) => r.url.path == '/exercises').length, 1);
  });

  test('a session logs sets, finishes, and shows in history with working volume', () async {
    final curl = (await repo.exercises()).firstWhere((e) => e.name == 'Hammer curl');
    final id = await repo.startSession();
    expect(await repo.startSession(), id, reason: 'only one active session');
    await repo.addSet(sessionClientId: id, exercise: curl, reps: 15, weightKg: 5, setType: 'warmup');
    await repo.addSet(sessionClientId: id, exercise: curl, reps: 10, weightKg: 12.5);
    await repo.addSet(sessionClientId: id, exercise: curl, reps: 8, weightKg: 12.5);
    final sets = await db.setsOf(id);
    expect(sets.map((s) => s.setNo), [1, 2, 3]);

    await repo.finishSession(id);
    expect(await repo.watchActiveSession().first, isNull);
    final h = (await repo.watchHistory().first).single;
    expect(h.sets, 3);
    expect(h.volumeKg, 225); // 125 + 100, warm-up excluded
    expect(h.exercises, ['Hammer curl']);
  });

  test('finishing an empty session throws it away', () async {
    final id = await repo.startSession();
    await repo.finishSession(id);
    expect(await repo.watchActiveSession().first, isNull);
    expect(await repo.watchHistory().first, isEmpty);
  });

  test('last time = sets from the most recent other session with that exercise', () async {
    final ex = await repo.exercises();
    final curl = ex.firstWhere((e) => e.name == 'Hammer curl');
    final squat = ex.firstWhere((e) => e.name == 'Goblet squat');
    final a = await repo.startSession();
    await repo.addSet(sessionClientId: a, exercise: curl, reps: 10, weightKg: 10);
    await repo.finishSession(a);
    final b = await repo.startSession();
    await repo.addSet(sessionClientId: b, exercise: curl, reps: 9, weightKg: 12.5);
    await repo.addSet(sessionClientId: b, exercise: curl, reps: 8, weightKg: 12.5);
    await repo.addSet(sessionClientId: b, exercise: squat, reps: 12, weightKg: 16);
    await repo.finishSession(b);
    final c = await repo.startSession();
    final last = await repo.lastTime(curl.id, excludingSession: c);
    expect(last.map((s) => s.reps), [9, 8]);
    expect(await repo.lastTime(curl.id, excludingSession: b), hasLength(1)); // falls back to session a
  });

  test('sync sends sessions and sets, clears dirty, and sends deletes', () async {
    final curl = (await repo.exercises()).first;
    final id = await repo.startSession();
    await repo.addSet(sessionClientId: id, exercise: curl, reps: 10, weightKg: 20);
    await repo.sync();
    final body = server.lastBody('/sync');
    expect((body['workout_sessions'] as List).single['client_id'], id);
    final sent = (body['workout_sets'] as List).single as Map;
    expect(
      [sent['session_client_id'], sent['exercise_id'], sent['reps'], sent['weight_kg'], sent['set_type']],
      [id, curl.id, 10, 20.0, 'normal'],
    );
    expect(await db.watchPendingCount().first, 0);

    final set = (await db.setsOf(id)).single;
    await repo.deleteSet(set);
    expect(await db.watchPendingCount().first, 1);
    await repo.sync();
    expect(((server.lastBody('/sync')['workout_sets'] as List).single as Map)['deleted'], true);
    expect(await db.select(db.workoutSets).get(), isEmpty, reason: 'removed once the server has the delete');

    await repo.discardSession(id);
    await repo.sync();
    expect(((server.lastBody('/sync')['workout_sessions'] as List).single as Map)['deleted'], true);
    expect(await db.select(db.workoutSessions).get(), isEmpty);
  });

  test('an edit made while a sync is in flight stays dirty', () async {
    final curl = (await repo.exercises()).first;
    final id = await repo.startSession();
    await repo.addSet(sessionClientId: id, exercise: curl, reps: 10, weightKg: 20);
    server.on('POST /sync', (_) async {
      final s = (await db.setsOf(id)).single;
      await repo.updateSet(s, reps: 11, weightKg: 20, setType: 'normal'); // user taps + mid-request
      return {'mapped': {}, 'rejected': [], 'targets_changed': null};
    });
    await repo.sync();
    final s = (await db.setsOf(id)).single;
    expect(s.reps, 11);
    expect(s.dirty, isTrue);
  });

  test('offline: sets are kept and pushed when the network returns', () async {
    final curl = (await repo.exercises()).first;
    server.offline = true;
    final id = await repo.startSession();
    await repo.addSet(sessionClientId: id, exercise: curl, reps: 10, weightKg: 20);
    await expectLater(repo.sync(), throwsA(anything));
    expect(await db.watchPendingCount().first, 2);
    server.offline = false;
    await repo.sync();
    expect(await db.watchPendingCount().first, 0);
  });

  test('pullWorkouts merges server history and drops sessions deleted elsewhere', () async {
    await repo.exercises();
    const sid = '6f1c1c86-1111-4c8e-9a0b-000000000001';
    var sessions = <Map<String, dynamic>>[
      {
        'ROWID': '900',
        'client_id': sid,
        'started_at': '2026-12-01 18:00:00',
        'ended_at': '2026-12-01 19:00:00',
        'sets': [
          {
            'client_id': '6f1c1c86-1111-4c8e-9a0b-0000000000a1',
            'exercise_id': '11',
            'set_no': '1',
            'reps': '10',
            'weight_kg': '12.50',
            'set_type': 'normal',
          },
        ],
      },
    ];
    server.on('GET /workouts', (_) => {'sessions': sessions});
    await repo.pullWorkouts();
    final h = (await repo.watchHistory().first).single;
    expect(
      [h.clientId, h.sets, h.volumeKg, h.exercises],
      [
        sid,
        1,
        125,
        ['Hammer curl'],
      ],
    );

    sessions = [];
    await repo.pullWorkouts();
    expect(await repo.watchHistory().first, isEmpty);
    expect(jsonDecode(jsonEncode(server.requests.last.url.queryParameters)), contains('from'));
  });
}
