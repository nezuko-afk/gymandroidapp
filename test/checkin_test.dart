import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/repository.dart';
import 'package:bulkup/features/progress/progress_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late AppDb db;
  late FakeServer server;
  late Repository repo;

  setUp(() {
    db = memoryDb();
    server = FakeServer()
      ..on('POST /sync', (_) => {'mapped': {}, 'rejected': [], 'targets_changed': null})
      ..on('GET /me', (_) => {'profile': null});
    repo = Repository(db, server.api());
  });
  tearDown(() => db.close());

  test('a second save in the same week edits the row instead of adding one', () async {
    await repo.saveCheckin(weekStart: '2030-01-07', weightKg: 58.4);
    await repo.saveCheckin(weekStart: '2030-01-07', weightKg: 58.9, waistCm: 76, note: 'after dinner');
    final rows = await repo.watchCheckins().first;
    expect(rows.length, 1);
    expect(rows.single.weightKg, 58.9);
    expect(rows.single.waistCm, 76);
    expect(rows.single.rev, 1);
    expect(rows.single.dirty, isTrue);
  });

  test('check-ins sync with the right payload, then clear the dirty flag', () async {
    await repo.saveCheckin(weekStart: '2030-01-07', weightKg: 58.4, waistCm: 75);
    await repo.sync();
    final body = server.lastBody('/sync');
    final c = (body['checkins'] as List).single as Map<String, dynamic>;
    expect(c['week_start'], '2030-01-07');
    expect(c['weight_kg'], 58.4);
    expect(c['waist_cm'], 75);
    expect((await repo.watchCheckins().first).single.dirty, isFalse);
  });

  test('pull merges server rows but never overwrites unsynced local edits', () async {
    server.on(
      'GET /checkins',
      (_) => {
        'checkins': [
          {'client_id': 'srv-2', 'week_start': '2030-01-14', 'weight_kg': '59.0', 'waist_cm': null, 'note': null},
          {'client_id': 'srv-1', 'week_start': '2030-01-07', 'weight_kg': '58.0', 'waist_cm': '74', 'note': 'hi'},
        ],
      },
    );
    await repo.saveCheckin(weekStart: '2030-01-07', weightKg: 58.4);
    await repo.pullCheckins();
    final rows = await repo.watchCheckins().first;
    expect(rows.map((r) => r.weekStart), ['2030-01-14', '2030-01-07']);
    expect(rows.last.weightKg, 58.4, reason: 'dirty local edit wins');
    expect(rows.first.weightKg, 59.0);
  });

  test('weeklyRate is the least-squares slope over the last four weeks', () {
    Checkin c(String w, double kg) =>
        Checkin(clientId: w, weekStart: w, weightKg: kg, rev: 0, dirty: false, photoState: 'none');
    final rows = [c('2030-01-28', 59.5), c('2030-01-21', 59.0), c('2030-01-14', 58.5), c('2030-01-07', 58.0)];
    expect(weeklyRate(rows)!, closeTo(0.5, 0.001));
    expect(weeklyRate([rows.first]), isNull);
  });
}
