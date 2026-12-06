import 'clock.dart';

/// One planned meal nudge. Times are IST wall-clock.
class Reminder {
  final int id;
  final DateTime at; // IST wall-clock, UTC-flagged like Ist.now()
  final String title, body;
  const Reminder(this.id, this.at, this.title, this.body);
}

/// Minutes after a meal time before we nudge.
const reminderDelayMin = 30;

/// A slot, reduced to what planning needs.
typedef PlanSlot = ({String id, String name, String timeHhmm});

/// Stable notification id: one per (day, slot position).
int reminderId(DateTime day, int slotIndex) =>
    (day.year % 100) * 1000000 + day.month * 10000 + day.day * 100 + slotIndex;

/// Nudges for the next [days] days (today included): one [reminderDelayMin] minutes after each
/// meal time, skipping times already past and slots already logged ("date|slotId" in [logged]).
/// Everything is rebuilt on each change, so logging a meal simply drops its nudge.
List<Reminder> planReminders({
  required List<PlanSlot> slots,
  required Set<String> logged,
  required DateTime nowIst,
  int days = 3,
}) {
  final out = <Reminder>[];
  final today = DateTime.utc(nowIst.year, nowIst.month, nowIst.day);
  for (var d = 0; d < days; d++) {
    final day = today.add(Duration(days: d));
    for (var i = 0; i < slots.length; i++) {
      final s = slots[i];
      if (logged.contains('${Ist.date(day)}|${s.id}')) continue;
      final at = day.add(Duration(minutes: Ist.hhmmToMinutes(s.timeHhmm) + reminderDelayMin));
      if (!at.isAfter(nowIst)) continue;
      out.add(
        Reminder(reminderId(day, i), at, '${s.name} not logged yet', 'Quick add what you ate? Takes a few seconds.'),
      );
    }
  }
  return out;
}
