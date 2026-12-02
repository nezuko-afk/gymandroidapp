import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/nutrition.dart';
import '../../core/theme.dart';
import '../../data/db.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';
import 'add_food_sheet.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(syncProvider.notifier).refreshDay(ref.read(selectedDateProvider)));
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(selectedDateProvider);
    final logs = ref.watch(dayLogsProvider(date)).value ?? const <MealLog>[];
    final slots = ref.watch(slotsProvider).value ?? const <Slot>[];
    final targets = ref.watch(targetsProvider);
    final profile = ref.watch(meProvider).value?['profile'] as Map<String, dynamic>?;

    final total = logs.fold(
      Macros.zero,
      (a, l) => a + Macros(kcal: l.kcal, protein: l.protein, carbs: l.carbs, fat: l.fat),
    );
    final isToday = date == Ist.today();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: BColors.limeInk,
          backgroundColor: BColors.lime,
          onRefresh: () => ref.read(syncProvider.notifier).refreshDay(date),
          child: ListView(
            padding: pagePadding(context, bottom: 110),
            children: [
              _Header(name: profile?['name'] as String?, date: date),
              const SizedBox(height: 18),
              _WeekStrip(selected: date),
              const SizedBox(height: 18),
              _SummaryCard(total: total, targets: targets),
              SectionHeader(isToday ? "Today's meals" : 'Meals', trailing: Text('${logs.length} items')),
              for (final s in slots) ...[
                _SlotCard(
                  name: s.name,
                  time: s.timeHhmm,
                  items: logs.where((l) => l.slotId == s.id).toList(),
                  highlight: isToday && _isCurrentSlot(slots, s),
                  onAdd: () => showAddFoodSheet(context, date: date, slotId: s.id),
                ),
                const SizedBox(height: 10),
              ],
              if (logs.any((l) => l.slotId == null || !slots.any((s) => s.id == l.slotId)))
                _SlotCard(
                  name: 'Other',
                  time: null,
                  items: logs.where((l) => l.slotId == null || !slots.any((s) => s.id == l.slotId)).toList(),
                  onAdd: () => showAddFoodSheet(context, date: date),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Round "+" on small phones / large text, so it doesn't cover content.
        tooltip: 'Log food',
        isExtended: MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(1) < 1.2,
        backgroundColor: BColors.lime,
        foregroundColor: BColors.limeInk,
        shape: const StadiumBorder(),
        onPressed: () => showAddFoodSheet(context, date: date, slotId: isToday ? _currentSlotId(slots) : null),
        icon: const Icon(Icons.add),
        label: const Text('Log food', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  /// The slot whose time window we're in: the latest slot that has started.
  static String? _currentSlotId(List<Slot> slots) {
    if (slots.isEmpty) return null;
    final now = Ist.minutesOfDay();
    Slot current = slots.first;
    for (final s in slots) {
      if (Ist.hhmmToMinutes(s.timeHhmm) <= now) current = s;
    }
    return current.id;
  }

  static bool _isCurrentSlot(List<Slot> slots, Slot s) => _currentSlotId(slots) == s.id;
}

class _Header extends ConsumerWidget {
  const _Header({required this.name, required this.date});
  final String? name;
  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final h = Ist.now().hour;
    final greet = h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
    final first = (name ?? '').trim().split(' ').first;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(first.isEmpty ? greet : '$greet, $first', style: t.bodySmall),
              const SizedBox(height: 2),
              Text(DateFormat('EEEE, d MMM').format(Ist.parseDate(date)), style: t.headlineMedium),
            ],
          ),
        ),
        const _SyncBadge(),
      ],
    );
  }
}

class _SyncBadge extends ConsumerWidget {
  const _SyncBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(syncProvider);
    final pending = ref.watch(pendingCountProvider).value ?? 0;
    final (icon, label, tone) = switch (status) {
      SyncStatus.syncing => (Icons.sync, 'Syncing', PillTone.muted),
      SyncStatus.offline => (Icons.cloud_off_outlined, pending > 0 ? '$pending offline' : 'Offline', PillTone.outline),
      SyncStatus.error => (Icons.error_outline, 'Retry', PillTone.outline),
      SyncStatus.idle when pending > 0 => (Icons.cloud_upload_outlined, '$pending pending', PillTone.outline),
      SyncStatus.idle => (Icons.cloud_done_outlined, 'Synced', PillTone.olive),
    };
    return Pill(label, icon: icon, tone: tone, dense: true, onTap: () => ref.read(syncProvider.notifier).syncNow());
  }
}

/// Mon–Sun chips: lime = selected day, olive = a day with entries.
class _WeekStrip extends ConsumerWidget {
  const _WeekStrip({required this.selected});
  final String selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = Ist.now();
    final monday = Ist.weekStart(today);
    final days = [for (var i = 0; i < 7; i++) monday.add(Duration(days: i))];
    final logged = ref.watch(loggedDatesProvider((Ist.date(days.first), Ist.date(days.last)))).value ?? const {};
    final todayStr = Ist.date(today);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('This week', style: Theme.of(context).textTheme.titleMedium)),
            Text('${logged.length}/7 days logged', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(38),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final d = Ist.date(days[i]);
              final future = d.compareTo(todayStr) > 0;
              final tone = d == selected
                  ? PillTone.lime
                  : logged.contains(d)
                  ? PillTone.olive
                  : PillTone.muted;
              return Pill(
                DateFormat('EEE').format(days[i]),
                tone: tone,
                dense: true,
                onTap: future
                    ? null
                    : () {
                        ref.read(selectedDateProvider.notifier).select(d);
                        ref.read(syncProvider.notifier).refreshDay(d);
                      },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.total, required this.targets});
  final Macros total;
  final Targets? targets;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final tg = targets;
    final left = tg == null ? null : tg.kcal - total.kcal.round();

    return BCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, c) {
              // Ring beside the text on most phones; stacked on very narrow
              // screens or with large font settings.
              final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4);
              final stacked = c.maxWidth < 270 * scale;
              final ring = RingGauge(
                size: (c.maxWidth * 0.42).clamp(108.0, 140.0),
                progress: tg == null || tg.kcal == 0 ? 0 : total.kcal / tg.kcal,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${total.kcal.round()}', style: t.headlineMedium),
                    Text(tg == null ? 'kcal' : 'of ${tg.kcal}', style: t.bodySmall),
                  ],
                ),
              );
              final info = Column(
                crossAxisAlignment: stacked ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                children: [
                  Text(left == null ? 'Calories' : (left >= 0 ? 'Left to eat' : 'Over target'), style: t.bodySmall),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      left == null ? '—' : '${left.abs()} kcal',
                      maxLines: 1,
                      style: t.headlineMedium?.copyWith(fontSize: 28),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (left != null && left > 0)
                    Text(
                      _nudge(left),
                      textAlign: stacked ? TextAlign.center : TextAlign.start,
                      style: t.bodySmall?.copyWith(color: BColors.text.withValues(alpha: 0.8), height: 1.35),
                    ),
                ],
              );
              if (stacked) return Column(children: [ring, const SizedBox(height: 16), info]);
              return Row(
                children: [
                  ring,
                  const SizedBox(width: 18),
                  Expanded(child: info),
                ],
              );
            },
          ),
          if (tg != null) ...[
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: MacroBar(label: 'Protein', value: total.protein, target: tg.protein, color: BColors.protein),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: MacroBar(label: 'Carbs', value: total.carbs, target: tg.carbs, color: BColors.carbs),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: MacroBar(label: 'Fat', value: total.fat, target: tg.fat, color: BColors.fat),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// A concrete, low-effort way to close the gap — for low appetites.
  static String _nudge(int left) {
    if (left >= 900) return 'Big gap — try a banana-peanut-butter shake (~600 kcal) between meals.';
    if (left >= 400) return 'A handful of peanuts + a glass of milk is ~400 kcal.';
    if (left >= 150) return 'Almost there — a spoon of ghee on dal or 2 eggs closes it.';
    return 'Nearly done for the day.';
  }
}

class _SlotCard extends StatelessWidget {
  const _SlotCard({
    required this.name,
    required this.time,
    required this.items,
    required this.onAdd,
    this.highlight = false,
  });
  final String name;
  final String? time;
  final List<MealLog> items;
  final VoidCallback onAdd;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final kcal = items.fold<double>(0, (a, l) => a + l.kcal);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(BRadius.card),
        border: Border.all(color: highlight ? BColors.lime.withValues(alpha: 0.6) : Colors.transparent),
      ),
      child: BCard(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(name, style: t.titleMedium),
                          if (highlight) const Pill('Now', tone: PillTone.lime, dense: true),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [if (time != null) _fmt(time!), if (items.isNotEmpty) '${kcal.round()} kcal'].join(' · '),
                        style: t.bodySmall,
                      ),
                    ],
                  ),
                ),
                AddButton(onTap: onAdd, tooltip: 'Add to $name'),
              ],
            ),
            if (items.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              for (final l in items) _LogRow(log: l),
            ],
          ],
        ),
      ),
    );
  }

  static String _fmt(String hhmm) {
    final m = Ist.hhmmToMinutes(hhmm);
    return DateFormat('h:mm a').format(DateTime.utc(2000, 1, 1, m ~/ 60, m % 60));
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({required this.log});
  final MealLog log;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final portion = log.unit == null || log.unit == 'g' || log.qty == null
        ? '${trimNum(log.grams)} g'
        : '${trimNum(log.qty!)} ${log.unit}';
    return InkWell(
      onTap: () => showEditLogSheet(context, log),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: BColors.lime, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.foodName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Text('$portion · ${trimNum(log.protein)}g protein', style: t.bodySmall),
                  if (log.syncError != null)
                    Text("Couldn't sync: ${log.syncError}", style: t.bodySmall?.copyWith(color: BColors.danger)),
                ],
              ),
            ),
            if (log.dirty)
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: Icon(Icons.schedule, size: 14, color: BColors.muted),
              ),
            Text('${log.kcal.round()}', style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(' kcal', style: t.bodySmall),
          ],
        ),
      ),
    );
  }
}
