// Renders every screen on a range of phone sizes, in portrait and landscape,
// at normal and large font settings. Flutter fails a widget test on any
// layout overflow ("RenderFlex overflowed…"), so these pass only if every
// screen fits.
import 'package:bulkup/app.dart';
import 'package:bulkup/data/providers.dart';
import 'package:bulkup/data/repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const devices = <String, Size>{
  'small phone 320x568': Size(320, 568),
  'compact Android 360x640': Size(360, 640),
  'iPhone-size 390x844': Size(390, 844),
  'large Android 412x915': Size(412, 915),
  'landscape 844x390': Size(844, 390),
  'tablet 800x1280': Size(800, 1280),
};

const textScales = [1.0, 2.0]; // 2.0 is clamped to 1.35 by the app

/// Lets real async work (the in-memory database) finish, then settles
/// animations. Repeated because one step can trigger the next.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    await tester.pumpAndSettle();
  }
}

/// Scrolls [f] into view (small screens scroll), taps it, settles.
Future<void> tapOn(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    // Lazily-built list: scroll the main list until the item exists.
    await tester.scrollUntilVisible(f, 150, scrollable: find.byType(Scrollable).hitTestable().first);
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await settle(tester);
}

void main() {
  for (final MapEntry(key: name, value: size) in devices.entries) {
    for (final scale in textScales) {
      testWidgets('all screens fit — $name, text x$scale', timeout: const Timeout(Duration(seconds: 90)), (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final db = memoryDb();
        final server = FakeServer()
          ..on(
            'GET /foods',
            (_) => {
              'foods': [foodJson(), foodJson(id: '102', name: 'Peanut butter, smooth, unsweetened (homemade style)')],
            },
          )
          ..on(
            'POST /onboarding',
            (_) => {
              ...mePayload(),
              'calc': {'bmr': 1650, 'tdee': 2430},
            },
          )
          ..on('POST /sync', (_) => {'mapped': {}, 'rejected': [], 'targets_changed': null})
          ..on('GET /day', (_) => {'date': '2026-12-02', 'by_slot': {}});
        final auth = FakeAuth(signedIn: false);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authProvider.overrideWithValue(auth),
              onlineEventsProvider.overrideWithValue(const Stream.empty()),
              dbProvider.overrideWithValue(db),
              apiProvider.overrideWithValue(server.api()),
            ],
            child: const BulkUpApp(),
          ),
        );
        await settle(tester);

        // 1. Sign-in
        expect(find.text('Sign in'), findsOneWidget);
        await tapOn(tester, find.text('Sign in'));

        // 2. Onboarding: no profile yet (GET /me → 404)
        expect(find.text('About you'), findsOneWidget);
        await tapOn(tester, find.text('Select date'));
        await tapOn(tester, find.text('OK'));
        await tapOn(tester, find.text('Continue'));

        expect(find.text('Your body today'), findsOneWidget);
        await tester.enterText(find.byKey(const Key('height')), '180');
        await tester.scrollUntilVisible(
          find.byKey(const Key('weight')),
          100,
          scrollable: find.byType(Scrollable).hitTestable().first,
        );
        await tester.enterText(find.byKey(const Key('weight')), '64');
        await tapOn(tester, find.text('Continue'));

        expect(find.text('Training & goal'), findsOneWidget);
        await tapOn(tester, find.text('Continue'));

        expect(find.text('Your appetite'), findsOneWidget);
        await tapOn(tester, find.text('Calculate my targets'));

        // 3. Targets reveal
        expect(find.text('2730'), findsOneWidget);
        await tapOn(tester, find.text('Start logging'));

        // 4. Today, empty and then with entries
        expect(find.byTooltip('Log food'), findsOneWidget);
        final repo = Repository(db, server.api());
        final date = ProviderScope.containerOf(tester.element(find.byType(BulkUpApp))).read(selectedDateProvider);
        // Database futures run in the test's fake-async zone: start them,
        // then pump until they complete.
        final seeded = repo.searchRemote('dal').then((foods) async {
          for (final f in foods) {
            await repo.addLog(food: f, date: date, slotId: '1', unit: 'katori', qty: 2.5, grams: 375);
          }
        });
        await settle(tester);
        await seeded;
        await settle(tester);
        await tester.scrollUntilVisible(
          find.textContaining('Peanut butter'),
          150,
          scrollable: find.byType(Scrollable).hitTestable().first,
        );
        expect(find.textContaining('Peanut butter'), findsWidgets);

        // The FAB steps aside while scrolling down (BUG-05) and returns on the way up.
        await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, 3000));
        await settle(tester);

        // 5. Add-food sheet → search → portion picker
        await tapOn(tester, find.byTooltip('Log food'));
        await tester.enterText(find.byType(TextField).last, 'dal');
        await tester.pump(const Duration(milliseconds: 400));
        await settle(tester);
        await tapOn(tester, find.text('Toor dal (cooked)').last);
        expect(find.text('Portion'), findsOneWidget);
        final add = find.textContaining('Add to log');
        await tapOn(tester, add);

        // 6. Edit sheet for an existing entry
        // List is back at the top after the FAB check; scroll to the entry.
        for (var i = 0; i < 30 && find.text('Toor dal (cooked)').evaluate().isEmpty; i++) {
          await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -150));
          await tester.pumpAndSettle();
        }
        await tapOn(tester, find.text('Toor dal (cooked)').first);
        expect(find.text('Remove entry'), findsOneWidget);
        await tester.tapAt(const Offset(5, 5)); // dismiss
        await settle(tester);

        // 7. Other tabs
        for (final tab in ['Train', 'Progress', 'Profile']) {
          await tapOn(tester, find.text(tab).last);
        }
        await tester.scrollUntilVisible(
          find.text('Sign out'),
          150,
          scrollable: find.byType(Scrollable).hitTestable().first,
        );
        expect(find.text('Sign out'), findsOneWidget);

        // Tear down: dispose providers (cancels sync timers), close the db.
        await tester.pumpWidget(const SizedBox());
        final closing = db.close();
        await settle(tester);
        await closing;
      });
    }
  }
}
