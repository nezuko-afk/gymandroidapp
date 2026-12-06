import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/nutrition.dart';
import '../../core/progress.dart';
import '../../core/theme.dart';
import '../../data/db.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';
import '../today/today_screen.dart' show SyncBadge;

/// Least-squares weight change in kg per week over the last [n] check-ins.
/// Null with fewer than 2 points.
double? weeklyRate(List<Checkin> newestFirst, {int n = 4}) {
  final pts = newestFirst.take(n).toList().reversed.toList();
  if (pts.length < 2) return null;
  final xs = [for (final c in pts) Ist.parseDate(c.weekStart).millisecondsSinceEpoch / (7 * 86400000)];
  final ys = [for (final c in pts) c.weightKg];
  final mx = xs.reduce((a, b) => a + b) / xs.length, my = ys.reduce((a, b) => a + b) / ys.length;
  var num = 0.0, den = 0.0;
  for (var i = 0; i < xs.length; i++) {
    num += (xs[i] - mx) * (ys[i] - my);
    den += (xs[i] - mx) * (xs[i] - mx);
  }
  return den == 0 ? null : num / den;
}

String fmtDelta(double v, String unit) =>
    '${v > 0
        ? '+'
        : v < 0
        ? '−'
        : ''}${v.abs().toStringAsFixed(2)} $unit';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(syncProvider.notifier).refreshCheckins());
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final all = ref.watch(checkinsProvider).value ?? const <Checkin>[];
    final week = Ist.date(Ist.weekStart(Ist.now()));
    final thisWeek = all.where((c) => c.weekStart == week).firstOrNull;
    final rate = weeklyRate(all);
    final week7 = ref.watch(weekSummaryProvider).value;
    final targets = ref.watch(targetsProvider);
    final strength = ref.watch(strengthProvider).value ?? const <Strength>[];
    final waists = [
      for (final c in all.reversed)
        if (c.waistCm != null) c.waistCm!,
    ];
    final first = all.isEmpty ? null : all.last, last = all.isEmpty ? null : all.first;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: BColors.limeInk,
          backgroundColor: BColors.lime,
          onRefresh: () => ref.read(syncProvider.notifier).refreshCheckins(),
          child: MaxWidth(
            child: ListView(
              padding: pagePadding(context),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Progress', style: t.headlineMedium)),
                    const SyncBadge(),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'One weigh-in a week. Same morning, same conditions.',
                  style: t.bodyMedium?.copyWith(color: BColors.muted),
                ),
                const SizedBox(height: 18),
                BCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        thisWeek == null ? 'This week\'s check-in' : 'This week: ${thisWeek.weightKg} kg',
                        style: t.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        thisWeek == null
                            ? 'Week of ${DateFormat('d MMM').format(Ist.parseDate(week))}. Not logged yet.'
                            : 'Logged. Tap to change it.',
                        style: t.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          key: const Key('log-checkin'),
                          onPressed: () => showCheckinSheet(context, week: week, existing: thisWeek ?? all.firstOrNull),
                          icon: Icon(thisWeek == null ? Icons.monitor_weight_outlined : Icons.edit_outlined),
                          label: Text(thisWeek == null ? 'Log weigh-in' : 'Edit weigh-in'),
                        ),
                      ),
                    ],
                  ),
                ),
                if (all.length >= 2) ...[
                  SectionHeader('Trend'),
                  BCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TileRow(
                          children: [
                            StatTile(value: '${last!.weightKg}', label: 'kg now'),
                            StatTile(value: fmtDelta(last.weightKg - first!.weightKg, 'kg'), label: 'since start'),
                            StatTile(value: rate == null ? '–' : fmtDelta(rate, ''), label: 'kg / week'),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 140,
                          child: CustomPaint(
                            key: const Key('weight-chart'),
                            size: Size.infinite,
                            painter: _LineChart([...all.take(12)].reversed.map((c) => c.weightKg).toList()),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(_adviceFor(all.length, rate), style: t.bodySmall),
                      ],
                    ),
                  ),
                ],
                if (week7 != null) ...[
                  SectionHeader('Last 7 days'),
                  _WeekCard(
                    summary: week7,
                    targets: targets,
                    weightDelta: all.length >= 2 ? all[0].weightKg - all[1].weightKg : null,
                  ),
                ],
                if (waists.length >= 2) ...[
                  SectionHeader('Waist'),
                  BCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TileRow(
                          children: [
                            StatTile(value: '${waists.last}', label: 'cm now'),
                            StatTile(value: fmtDelta(waists.last - waists.first, 'cm'), label: 'since start'),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 100,
                          child: CustomPaint(
                            key: const Key('waist-chart'),
                            size: Size.infinite,
                            painter: _LineChart(waists.length > 12 ? waists.sublist(waists.length - 12) : waists),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'A waist that grows slower than your weight means the gain is mostly muscle.',
                          style: t.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
                if (strength.isNotEmpty) ...[
                  SectionHeader('Strength', trailing: Text('est. 1RM')),
                  for (final st in strength.take(6))
                    Padding(padding: const EdgeInsets.only(bottom: 8), child: _StrengthRow(st)),
                ],
                SectionHeader('Check-ins', trailing: all.isEmpty ? null : Text('${all.length}')),
                if (all.isEmpty)
                  Text('Your first weigh-in shows here.', style: t.bodyMedium?.copyWith(color: BColors.muted)),
                for (final c in all)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: BCard(
                      onTap: () => showCheckinSheet(context, week: c.weekStart, existing: c),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Week of ${DateFormat('d MMM yyyy').format(Ist.parseDate(c.weekStart))}',
                                  style: t.titleSmall,
                                ),
                                if (c.note != null && c.note!.isNotEmpty)
                                  Text(c.note!, style: t.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${c.weightKg} kg', style: t.titleMedium),
                              if (c.waistCm != null) Text('waist ${c.waistCm} cm', style: t.bodySmall),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Plain-words reading of the trend, matching the server's rule
/// (needs 4 check-ins; nudges calories if gain < 0.1 kg/week).
String _adviceFor(int count, double? rate) {
  if (count < 4) return 'Calories adjust automatically after 4 weekly check-ins (${4 - count} to go).';
  if (rate == null) return '';
  if (rate < 0.10) return 'Gaining under 0.1 kg/week: your calorie target may be raised.';
  if (rate > 0.50) return 'Gaining over 0.5 kg/week: your calorie target may be trimmed.';
  return 'On track: ${rate.toStringAsFixed(2)} kg/week is a lean gain pace.';
}

class _LineChart extends CustomPainter {
  _LineChart(this.values, {this.dots = true});
  final List<double> values;
  final bool dots;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final lo = values.reduce((a, b) => a < b ? a : b) - 0.5, hi = values.reduce((a, b) => a > b ? a : b) + 0.5;
    Offset at(int i) => Offset(
      size.width * i / (values.length - 1),
      size.height - (values[i] - lo) / (hi - lo) * (size.height - 8) - 4,
    );
    final grid = Paint()
      ..color = BColors.muted.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    for (var g = 0; g < 3 && dots; g++) {
      final y = size.height * g / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = BColors.lime
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    for (var i = 0; i < values.length && dots; i++) {
      canvas.drawCircle(at(i), 4, Paint()..color = BColors.lime);
    }
  }

  @override
  bool shouldRepaint(_LineChart old) => old.values.join() != values.join();
}

Future<void> showCheckinSheet(BuildContext context, {required String week, Checkin? existing}) {
  // A floating snackbar would sit on top of the Save button on small phones.
  ScaffoldMessenger.of(context).clearSnackBars();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (_) => _CheckinSheet(week: week, existing: existing),
  );
}

class _CheckinSheet extends ConsumerStatefulWidget {
  const _CheckinSheet({required this.week, this.existing});
  final String week;
  final Checkin? existing;

  @override
  ConsumerState<_CheckinSheet> createState() => _CheckinSheetState();
}

class _CheckinSheetState extends ConsumerState<_CheckinSheet> {
  late final _kg = TextEditingController(text: widget.existing?.weightKg.toString() ?? '');
  late final _waist = TextEditingController(text: widget.existing?.waistCm?.toString() ?? '');
  late final _note = TextEditingController(text: widget.existing?.note ?? '');

  double? _num(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  bool get _valid {
    final w = _num(_kg);
    final ok = w != null && w >= 30 && w <= 200;
    final wa = _waist.text.trim().isEmpty || (_num(_waist) != null && _num(_waist)! >= 40 && _num(_waist)! <= 200);
    return ok && wa;
  }

  @override
  void dispose() {
    _kg.dispose();
    _waist.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ref
        .read(repoProvider)
        .saveCheckin(
          weekStart: widget.week,
          weightKg: _num(_kg)!,
          waistCm: _waist.text.trim().isEmpty ? null : _num(_waist),
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        );
    if (mounted) Navigator.pop(context);
    ref.read(syncProvider.notifier).schedule(const Duration(seconds: 1));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final dec = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Week of ${DateFormat('d MMM yyyy').format(Ist.parseDate(widget.week))}', style: t.titleLarge),
          const SizedBox(height: 16),
          TextField(
            key: const Key('checkin-kg'),
            controller: _kg,
            autofocus: widget.existing == null,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: dec,
            decoration: const InputDecoration(labelText: 'Weight (kg)'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('checkin-waist'),
            controller: _waist,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: dec,
            decoration: const InputDecoration(labelText: 'Waist (cm), optional'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('checkin-note'),
            controller: _note,
            maxLength: 500,
            decoration: const InputDecoration(labelText: 'Note, optional'),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('save-checkin'),
              onPressed: _valid ? _save : null,
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.summary, required this.targets, required this.weightDelta});
  final WeekSummary summary;
  final Targets? targets;
  final double? weightDelta;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final tg = targets;
    final s = summary;
    String pct(double v, int target) => target <= 0 ? '' : ' · ${(v / target * 100).round()}%';
    return BCard(
      key: const Key('week-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TileRow(
            children: [
              StatTile(
                value: s.daysLogged == 0 ? '–' : '${s.avgKcal.round()}',
                label: 'avg kcal${tg == null ? '' : pct(s.avgKcal, tg.kcal)}',
              ),
              StatTile(
                value: s.daysLogged == 0 ? '–' : '${s.avgProtein.round()}',
                label: 'avg protein g${tg == null ? '' : pct(s.avgProtein, tg.protein)}',
              ),
              StatTile(
                value: '${s.workouts}',
                label: countLabel(s.workouts, 'workout').replaceFirst(RegExp(r'^\d+ '), ''),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(_verdict(s, tg), style: t.bodySmall),
        ],
      ),
    );
  }

  static String _verdict(WeekSummary s, Targets? tg) {
    if (s.daysLogged < 3) return 'Log at least 3 days of food to see how your eating compares to your target.';
    if (tg == null) return 'Averages cover the ${s.daysLogged} days you logged food.';
    final k = s.avgKcal / tg.kcal;
    final food = k < 0.9
        ? 'You are eating about ${(tg.kcal - s.avgKcal).round()} kcal under target on logged days. Under-eating is the usual reason a bulk stalls.'
        : k > 1.1
        ? 'You are about ${(s.avgKcal - tg.kcal).round()} kcal over target on logged days.'
        : 'Calories are on target.';
    return '$food Averages cover the ${s.daysLogged} days you logged food.';
  }
}

class _StrengthRow extends StatelessWidget {
  const _StrengthRow(this.s);
  final Strength s;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final delta = s.latest - s.first;
    return BCard(
      key: Key('strength-${s.exerciseId}'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.name, style: t.titleSmall),
                Text(
                  s.points.length < 2
                      ? '1 session so far'
                      : '${fmtDelta(delta, 'kg')} over ${countLabel(s.points.length, 'session')}',
                  style: t.bodySmall,
                ),
              ],
            ),
          ),
          if (s.points.length >= 2)
            SizedBox(
              width: 64,
              height: 28,
              child: CustomPaint(painter: _LineChart(s.points.map((p) => p.$2).toList(), dots: false)),
            ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${s.latest.toStringAsFixed(1)} kg', style: t.titleMedium),
              if (s.isPr) Text('New PR', style: t.bodySmall?.copyWith(color: BColors.lime)),
            ],
          ),
        ],
      ),
    );
  }
}
