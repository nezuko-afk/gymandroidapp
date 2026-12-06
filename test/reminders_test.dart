import 'package:bulkup/core/clock.dart';
import 'package:bulkup/core/reminders.dart';
import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const _slots = <PlanSlot>[(id: '1', name: 'Breakfast', timeHhmm: '08:00'), (id: '2', name: 'Lunch', timeHhmm: '13:30')];

void main() {
  group('planReminders', () {
    test('one nudge 30 min after each meal time, for 3 days, skipping times already past', () {
      final now = DateTime.utc(2030, 1, 7, 9, 0); // 9:00 IST, after breakfast's 8:30 nudge
      final plan = planReminders(slots: _slots, logged: {}, nowIst: now);
      // today: only lunch (14:00); then breakfast + lunch for each of the next 2 days
      expect(plan.length, 5);
      expect(plan.first.at, DateTime.utc(2030, 1, 7, 14, 0));
      expect(plan.first.title, 'Lunch not logged yet');
      expect(plan[1].at, DateTime.utc(2030, 1, 8, 8, 30));
      expect(plan.map((r) => r.id).toSet().length, 5, reason: 'ids are unique');
    });

    test('a logged slot drops its nudge for that day only', () {
      final now = DateTime.utc(2030, 1, 7, 6, 0);
      final plan = planReminders(slots: _slots, logged: {'2030-01-07|1'}, nowIst: now);
      expect(plan.any((r) => r.at == DateTime.utc(2030, 1, 7, 8, 30)), isFalse);
      expect(plan.any((r) => r.at == DateTime.utc(2030, 1, 8, 8, 30)), isTrue);
    });

    test('no slots, no nudges', () {
      expect(planReminders(slots: const [], logged: {}, nowIst: DateTime.utc(2030, 1, 7)), isEmpty);
    });

    test('ids are stable for the same day and slot position', () {
      expect(reminderId(DateTime.utc(2030, 1, 7), 1), reminderId(DateTime.utc(2030, 1, 7), 1));
      expect(reminderId(DateTime.utc(2030, 1, 7), 1), isNot(reminderId(DateTime.utc(2030, 1, 8), 1)));
    });
  });

  group('scheduler', () {
    late AppDb db;
    late FakeNotifier fake;
    late ProviderContainer c;

    setUp(() async {
      db = memoryDb();
      fake = FakeNotifier();
      // A slot well inside every day so some nudge is always in the future: 23:00.
      await db
          .into(db.slots)
          .insert(SlotsCompanion.insert(id: '1', name: 'Late snack', timeHhmm: '23:00', sortOrder: 1));
      c = ProviderContainer(
        overrides: [dbProvider.overrideWithValue(db), reminderNotifierProvider.overrideWithValue(fake)],
      );
      c.listen(reminderSchedulerProvider, (_, _) {});
      c.listen(slotsProvider, (_, _) {});
    });
    tearDown(() async {
      c.dispose();
      await db.close();
    });

    Future<void> pump() => Future.delayed(const Duration(milliseconds: 50));

    test('off by default: nothing is scheduled', () async {
      await pump();
      expect(fake.scheduled, isEmpty);
    });

    test('switching on asks for permission and schedules; switching off clears', () async {
      expect(await c.read(remindersEnabledProvider.notifier).set(true), isTrue);
      await pump();
      expect(fake.permissionAsks, 1);
      expect(fake.scheduled, isNotEmpty);
      expect(fake.scheduled.every((r) => r.title == 'Late snack not logged yet'), isTrue);

      await c.read(remindersEnabledProvider.notifier).set(false);
      await pump();
      expect(fake.scheduled, isEmpty);
    });

    test('declining the permission leaves reminders off', () async {
      fake.grant = false;
      expect(await c.read(remindersEnabledProvider.notifier).set(true), isFalse);
      await pump();
      expect(c.read(remindersEnabledProvider), isFalse);
      expect(fake.scheduled, isEmpty);
    });

    test('logging a slot for a day drops that day\'s nudge', () async {
      await c.read(remindersEnabledProvider.notifier).set(true);
      await pump();
      final before = fake.scheduled.length;
      final day = Ist.date(Ist.now().add(const Duration(days: 1))); // tomorrow: always still ahead
      await db
          .into(db.mealLogs)
          .insert(
            MealLogsCompanion.insert(
              clientId: 'x',
              logDate: day,
              slotId: const Value('1'),
              foodId: '1',
              foodName: 'Rice',
              grams: 100,
              kcal: 100,
              protein: 1,
              carbs: 1,
              fat: 1,
              updatedAt: '2030-01-01 00:00:00',
            ),
          );
      await pump();
      expect(fake.scheduled.length, before - 1);
    });
  });
}
