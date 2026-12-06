// Regression tests for the E2E bugs (BUG-01 … BUG-09).
import 'dart:async';

import 'package:bulkup/core/clock.dart';
import 'package:bulkup/core/nutrition.dart';
import 'package:bulkup/core/theme.dart';
import 'package:bulkup/data/auth.dart';
import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/providers.dart';
import 'package:bulkup/data/repository.dart';
import 'package:bulkup/features/auth/sign_in_screen.dart';
import 'package:bulkup/features/today/today_screen.dart' show nudge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zcatalyst_sdk/zcatalyst_sdk.dart';

import 'helpers.dart';

void main() {
  group('BUG-03 friendly auth errors', () {
    test('cancel is silent, raw codes never shown', () {
      final c = friendlyAuthError(ZCatalystException(code: 'USER_CANCELLED', errorMessage: 'user cancelled login'));
      expect(c.cancelled, isTrue);

      final n = friendlyAuthError(Exception('SocketException: Failed host lookup'));
      expect(n.message, contains('offline'));

      final other = friendlyAuthError(ZCatalystException(code: 'INVALID_TOKEN', errorMessage: 'xyz'));
      expect(other.message, isNot(contains('ZCatalystException')));
      expect(other.message, isNot(contains('INVALID_TOKEN')));
    });

    test('sign-up: existing account gets a clear message', () {
      final e = friendlyAuthError(
        ZCatalystException(code: 'DUPLICATE_VALUE', errorMessage: 'User already exists'),
        signUp: true,
      );
      expect(e.message, 'That email already has an account. Sign in instead.');
    });
  });

  group('BUG-07 plurals', () {
    test('counts and units agree with quantity', () {
      expect(countLabel(1, 'item'), '1 item');
      expect(countLabel(2, 'item'), '2 items');
      expect(unitFor(1, 'cube'), 'cube');
      expect(unitFor(2, 'cube'), 'cubes');
      expect(unitFor(2.5, 'katori'), 'katoris');
      expect(unitFor(2, 'glass'), 'glasses');
      expect(unitFor(2, 'handful'), 'handfuls');
      expect(unitFor(3, 'tbsp'), 'tbsp');
      expect(unitFor(150, 'g'), 'g');
    });
  });

  test('BUG-09 nudge varies within a gap size', () {
    final big = {for (var s = 0; s < 8; s++) nudge(1200, s)};
    expect(big.length, greaterThan(1));
    expect(big.every((n) => n.startsWith('Big gap')), isTrue);
    expect(nudge(100, 3), 'Nearly done for the day.');
  });

  group('BUG-09 undo delete', () {
    late AppDb db;
    late FakeServer server;
    late Repository repo;
    setUp(() {
      db = memoryDb();
      server = FakeServer()
        ..on(
          'GET /foods',
          (_) => {
            'foods': [foodJson()],
          },
        )
        ..on('POST /sync', (_) => {'mapped': {}, 'rejected': []});
      repo = Repository(db, server.api());
    });
    tearDown(() => db.close());

    test('restores before and after the delete has synced', () async {
      final dal = (await repo.searchRemote('dal')).single;
      final date = Ist.today();
      await repo.addLog(food: dal, date: date, slotId: '1', unit: 'katori', qty: 1, grams: 150);
      final log = (await repo.watchDay(date).first).single;

      await repo.deleteLog(log.clientId);
      expect(await repo.watchDay(date).first, isEmpty);
      await repo.restoreLog(log);
      expect((await repo.watchDay(date).first).single.clientId, log.clientId);

      // Delete, sync (row is purged locally), then undo: it comes back as pending.
      await repo.deleteLog(log.clientId);
      await repo.sync();
      await repo.restoreLog(log);
      final back = (await repo.watchDay(date).first).single;
      expect(back.dirty, isTrue);
      await repo.sync();
      final sent = (server.lastBody('/sync')['meal_logs'] as List).single as Map;
      expect(sent['client_id'], log.clientId);
      expect(sent.containsKey('deleted'), isFalse);
    });
  });

  test('BUG-02 back online triggers a sync without waiting for the timer', () async {
    final db = memoryDb();
    final server = FakeServer()
      ..on(
        'GET /foods',
        (_) => {
          'foods': [foodJson()],
        },
      )
      ..on('POST /sync', (_) => {'mapped': {}, 'rejected': []});
    final online = StreamController<bool>.broadcast();
    await db.writeJson('me', mePayload());
    final c = ProviderContainer(
      overrides: [
        authProvider.overrideWithValue(FakeAuth()),
        dbProvider.overrideWithValue(db),
        reminderNotifierProvider.overrideWithValue(FakeNotifier()),
        apiProvider.overrideWithValue(server.api()),
        onlineEventsProvider.overrideWithValue(online.stream),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await online.close();
      await db.close();
    });

    c.read(sessionProvider);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(c.read(sessionProvider).phase, Phase.ready);
    c.read(syncProvider);

    server.offline = true;
    final repo = c.read(repoProvider);
    final dal =
        (await repo.searchLocal('dal')).firstOrNull ??
        await () async {
          server.offline = false;
          final f = (await repo.searchRemote('dal')).single;
          server.offline = true;
          return f;
        }();
    await repo.addLog(food: dal, date: Ist.today(), slotId: '1', unit: 'katori', qty: 1, grams: 150);
    await c.read(syncProvider.notifier).syncNow(); // fails: offline
    await Future<void>.delayed(const Duration(milliseconds: 2500)); // let any debounced retry fail too
    expect(c.read(syncProvider), SyncStatus.offline);
    expect(await db.pending(limit: 10), hasLength(1));

    server.offline = false;
    online.add(true);
    await Future<void>.delayed(const Duration(milliseconds: 3500));
    expect(c.read(syncProvider), SyncStatus.idle);
    expect(await db.pending(limit: 10), isEmpty);
  });

  group('BUG-01 create account', () {
    Future<FakeAuth> open(WidgetTester tester) async {
      final auth = FakeAuth(signedIn: false);
      final db = memoryDb();
      addTearDown(db.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWithValue(auth),
            dbProvider.overrideWithValue(db),
            reminderNotifierProvider.overrideWithValue(FakeNotifier()),
            onlineEventsProvider.overrideWithValue(const Stream.empty()),
          ],
          child: const MaterialApp(home: SignInScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      return auth;
    }

    testWidgets('validates, signs up and explains the email link', (tester) async {
      final auth = await open(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your name'), findsOneWidget);
      expect(find.text('Enter a valid email'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextFormField, 'Your name'), 'Pritam Patil');
      await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'new@example.com');
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await tester.pumpAndSettle();
      expect(auth.signUps, ['new@example.com']);
      expect(find.text('Check your email'), findsOneWidget);
    });

    testWidgets('existing email shows a friendly error', (tester) async {
      final auth = await open(tester);
      auth.signUpError = const AuthException('That email already has an account. Sign in instead.');
      await tester.enterText(find.widgetWithText(TextFormField, 'Your name'), 'Pritam');
      await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'pritam@example.com');
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await tester.pumpAndSettle();
      expect(find.text('That email already has an account. Sign in instead.'), findsOneWidget);
    });
  });

  testWidgets('BUG-10 snackbar Undo is lime on the dark snackbar', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: const Text('Removed'),
        action: SnackBarAction(label: 'Undo', onPressed: () {}),
      ),
    );
    await tester.pumpAndSettle();
    final text = tester.widget<Text>(find.text('Undo'));
    final style = DefaultTextStyle.of(tester.element(find.text('Undo'))).style.merge(text.style);
    final btn = tester.widget<TextButton>(find.ancestor(of: find.text('Undo'), matching: find.byType(TextButton)));
    final fg = btn.style?.foregroundColor?.resolve({}) ?? style.color;
    expect(fg, BColors.lime);
  });
}
