import 'dart:convert';
import 'dart:io';

import 'package:bulkup/data/api.dart';
import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/repository.dart';
import 'package:bulkup/features/train/train_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late AppDb db;
  late FakeServer server;
  late Directory tmp;
  late File photo;
  final puts = <Uri>[];
  var putStatus = 200;
  var putOffline = false;
  late Repository repo;

  setUp(() {
    db = memoryDb();
    tmp = Directory.systemTemp.createTempSync('photos');
    photo = File('${tmp.path}/a.jpg')..writeAsBytesSync([1, 2, 3, 4]);
    puts.clear();
    putStatus = 200;
    putOffline = false;
    server = FakeServer()
      ..on('POST /sync', (_) => {'mapped': {}, 'rejected': [], 'targets_changed': null})
      ..on('GET /me', (_) => {'profile': null})
      ..on('POST /photos/upload-url', (r) {
        final b = jsonDecode(r.body) as Map<String, dynamic>;
        return {
          'key': '1001/${b['week_start']}/${b['photo_type']}-${b['client_id']}.jpg',
          'url': 'https://bucket.test/put',
          'method': 'PUT',
          'headers': {'overwrite': 'true', 'Content-Type': 'image/jpeg'},
        };
      });
    repo = Repository(
      db,
      server.api(),
      putBytes: (url, headers, bytes) async {
        if (putOffline) throw const ApiException(0, 'offline');
        puts.add(url);
        expect(headers['overwrite'], 'true');
        expect(bytes, [1, 2, 3, 4]);
        return putStatus;
      },
    );
  });
  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  test('a photo is uploaded on sync and its key goes with the check-in', () async {
    await repo.saveCheckin(weekStart: '2030-01-07', weightKg: 58, photoPath: photo.path, photoType: 'front');
    expect((await repo.watchCheckins().first).single.photoState, 'pending');
    await repo.sync();
    expect(puts, hasLength(1));
    final c = (server.lastBody('/sync')['checkins'] as List).single as Map<String, dynamic>;
    expect(c['photo_type'], 'front');
    expect(c['photo_key'], startsWith('1001/2030-01-07/front-'));
    final row = (await repo.watchCheckins().first).single;
    expect(row.photoState, 'uploaded');
    expect(row.dirty, isFalse);
  });

  test('offline: the weight still syncs, the photo stays queued, and uploads next time', () async {
    await repo.saveCheckin(weekStart: '2030-01-07', weightKg: 58, photoPath: photo.path, photoType: 'vein_forearm');
    putOffline = true;
    await repo.sync();
    var c = (server.lastBody('/sync')['checkins'] as List).single as Map<String, dynamic>;
    expect(c.containsKey('photo_key'), isFalse);
    var row = (await repo.watchCheckins().first).single;
    expect(row.photoState, 'pending');
    expect(row.dirty, isTrue, reason: 'stays dirty so the next sync retries the upload');

    putOffline = false;
    await repo.sync();
    c = (server.lastBody('/sync')['checkins'] as List).single as Map<String, dynamic>;
    expect(c['photo_key'], isNotNull);
    row = (await repo.watchCheckins().first).single;
    expect([row.photoState, row.dirty], ['uploaded', false]);
  });

  test('a failed upload (server error) is retried, not lost', () async {
    await repo.saveCheckin(weekStart: '2030-01-07', weightKg: 58, photoPath: photo.path, photoType: 'front');
    putStatus = 500;
    await repo.sync();
    expect((await repo.watchCheckins().first).single.photoState, 'pending');
  });

  test('a photo file that has vanished is dropped without blocking the check-in', () async {
    await repo.saveCheckin(weekStart: '2030-01-07', weightKg: 58, photoPath: photo.path, photoType: 'front');
    photo.deleteSync();
    await repo.sync();
    final row = (await repo.watchCheckins().first).single;
    expect([row.photoState, row.photoPath, row.dirty], ['none', null, false]);
    expect(puts, isEmpty);
  });

  test('editing a check-in without a new photo keeps the uploaded one', () async {
    await repo.saveCheckin(weekStart: '2030-01-07', weightKg: 58, photoPath: photo.path, photoType: 'front');
    await repo.sync();
    final key = (await repo.watchCheckins().first).single.photoKey;
    await repo.saveCheckin(weekStart: '2030-01-07', weightKg: 58.5);
    final row = (await repo.watchCheckins().first).single;
    expect([row.photoKey, row.photoState], [key, 'uploaded']);
    await repo.sync();
    final c = (server.lastBody('/sync')['checkins'] as List).single as Map<String, dynamic>;
    expect(c['photo_key'], key);
  });

  test('pulling check-ins brings the photo key from the server', () async {
    server.on(
      'GET /checkins',
      (_) => {
        'checkins': [
          {
            'client_id': 'c1',
            'week_start': '2030-01-07',
            'weight_kg': '58',
            'photo_key': 'u/k.jpg',
            'photo_type': 'front',
          },
        ],
      },
    );
    await repo.pullCheckins();
    final row = (await repo.watchCheckins().first).single;
    expect([row.photoKey, row.photoState], ['u/k.jpg', 'uploaded']);
  });

  group('long-open workout sessions', () {
    test('a normal session shows its length', () {
      expect(sessionLength('2030-01-07 18:00:00', '2030-01-07 19:05:00'), const Duration(minutes: 65));
      expect(isStaleSession('2030-01-07 18:00:00', '2030-01-07 19:05:00'), isFalse);
    });
    test('a session ended days later (4479 min) shows no number and is flagged', () {
      expect(sessionLength('2030-01-07 18:00:00', '2030-01-10 20:39:00'), isNull);
      expect(isStaleSession('2030-01-07 18:00:00', '2030-01-10 20:39:00'), isTrue);
    });
    test('a session still open is stale once past six hours', () {
      final start = DateTime.parse('2030-01-07T18:00:00+05:30');
      expect(isStaleSession('2030-01-07 18:00:00', null, now: start.add(const Duration(hours: 2))), isFalse);
      expect(isStaleSession('2030-01-07 18:00:00', null, now: start.add(const Duration(hours: 30))), isTrue);
      expect(sessionLength('2030-01-07 18:00:00', null), isNull);
    });
    test('an end before the start is ignored', () {
      expect(sessionLength('2030-01-07 18:00:00', '2030-01-07 17:00:00'), isNull);
    });
  });
}
