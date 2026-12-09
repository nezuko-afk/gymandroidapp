import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/nutrition.dart' show countLabel;
import '../../core/theme.dart';
import '../../data/db.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';
import '../today/today_screen.dart' show SyncBadge;
import 'set_sheet.dart';

final _int = NumberFormat('#,##0');

/// "12.5", "40", "1.25" — no trailing zeros.
String fmtKg(double kg) {
  if (kg == kg.roundToDouble()) return kg.toInt().toString();
  final s = kg.toStringAsFixed(2);
  return s.endsWith('0') ? s.substring(0, s.length - 1) : s;
}

/// Parses an IST stamp ("YYYY-MM-DD HH:mm:ss") to an instant.
DateTime parseIst(String stamp) => DateTime.parse('${stamp.replaceFirst(' ', 'T')}+05:30');

/// A session open (or logged) longer than this is almost certainly one that was never ended.
const maxPlausibleSession = Duration(hours: 6);

/// How long a finished session ran. Null when it is still open, or when the span is so long
/// (a session left open overnight and ended later) that the number would be meaningless.
Duration? sessionLength(String startedAt, String? endedAt) {
  if (endedAt == null) return null;
  final d = parseIst(endedAt).difference(parseIst(startedAt));
  return d.isNegative || d > maxPlausibleSession ? null : d;
}

/// True for a session that was left open and is far past a normal workout.
bool isStaleSession(String startedAt, String? endedAt, {DateTime? now}) {
  final end = endedAt == null ? (now ?? DateTime.now()) : parseIst(endedAt);
  return end.difference(parseIst(startedAt)) > maxPlausibleSession;
}

String fmtDuration(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

double workingVolume(Iterable<WorkoutSet> sets) =>
    sets.where((s) => s.setType != 'warmup').fold(0.0, (a, s) => a + s.reps * s.weightKg);

/// "10×12.5 · 9×12.5 · 8×12.5" (warm-ups marked W).
String setsLine(List<WorkoutSet> sets) =>
    sets.map((s) => '${s.setType == 'warmup' ? 'W ' : ''}${s.reps}×${fmtKg(s.weightKg)}').join(' · ');

class TrainScreen extends ConsumerStatefulWidget {
  const TrainScreen({super.key});

  @override
  ConsumerState<TrainScreen> createState() => _TrainScreenState();
}

class _TrainScreenState extends ConsumerState<TrainScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(syncProvider.notifier).refreshWorkouts());
  }

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(activeSessionProvider);
    return Scaffold(
      body: SafeArea(
        child: switch (active) {
          AsyncData(value: final s?) => _ActiveWorkout(session: s),
          AsyncData() => const _TrainHome(),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- home

class _TrainHome extends ConsumerWidget {
  const _TrainHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final history = ref.watch(historyProvider).value ?? const <SessionSummary>[];
    final monday = '${Ist.date(Ist.weekStart(Ist.now()))} 00:00:00';
    final week = history.where((h) => h.startedAt.compareTo(monday) >= 0).toList();
    final weekVol = week.fold(0.0, (a, h) => a + h.volumeKg);
    final weekSets = week.fold(0, (a, h) => a + h.sets);

    return RefreshIndicator(
      color: BColors.limeInk,
      backgroundColor: BColors.lime,
      onRefresh: () => ref.read(syncProvider.notifier).refreshWorkouts(),
      child: MaxWidth(
        child: ListView(
          padding: pagePadding(context),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Row(
              children: [
                Expanded(child: Text('Train', style: t.headlineMedium)),
                const SyncBadge(),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Log sets between rest periods. Works with no signal too.',
              style: t.bodyMedium?.copyWith(color: BColors.muted),
            ),
            const SizedBox(height: 18),
            BCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('This week', style: t.titleMedium),
                  const SizedBox(height: 12),
                  TileRow(
                    children: [
                      StatTile(value: '${week.length}', label: week.length == 1 ? 'workout' : 'workouts'),
                      StatTile(value: '$weekSets', label: 'sets'),
                      StatTile(value: _int.format(weekVol), label: 'kg lifted'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('start-workout'),
                      onPressed: () => ref.read(repoProvider).startSession(),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start workout'),
                    ),
                  ),
                ],
              ),
            ),
            SectionHeader('History', trailing: history.isEmpty ? null : Text(countLabel(history.length, 'session'))),
            if (history.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No workouts yet. Finished sessions show up here with sets and volume.',
                  style: t.bodyMedium?.copyWith(color: BColors.muted),
                ),
              ),
            for (final h in history)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _HistoryCard(summary: h),
              ),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.summary});
  final SessionSummary summary;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final start = parseIst(summary.startedAt);
    final ist = Ist.now(start);
    final len = sessionLength(summary.startedAt, summary.endedAt);
    final mins = len?.inMinutes;
    final stale = isStaleSession(summary.startedAt, summary.endedAt);
    return BCard(
      onTap: () => showSessionDetail(context, summary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(DateFormat('EEE, d MMM · HH:mm').format(ist), style: t.titleMedium)),
              if (mins != null)
                Pill('$mins min', dense: true)
              else if (stale)
                const Pill('left open', tone: PillTone.muted, dense: true),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${summary.sets} ${summary.sets == 1 ? 'set' : 'sets'} · ${_int.format(summary.volumeKg)} kg',
            style: t.bodyMedium?.copyWith(color: BColors.lime, fontWeight: FontWeight.w600),
          ),
          if (summary.exercises.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(summary.exercises.join(', '), style: t.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ],
      ),
    );
  }
}

Future<void> showSessionDetail(BuildContext context, SessionSummary summary) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (_) => _SessionDetail(summary: summary),
);

class _SessionDetail extends ConsumerWidget {
  const _SessionDetail({required this.summary});
  final SessionSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final sets = ref.watch(sessionSetsProvider(summary.clientId)).value ?? const <WorkoutSet>[];
    final groups = groupByExercise(sets);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(DateFormat('EEEE, d MMM · HH:mm').format(Ist.now(parseIst(summary.startedAt))), style: t.titleLarge),
          const SizedBox(height: 4),
          Text('${summary.sets} sets · ${_int.format(summary.volumeKg)} kg working volume', style: t.bodySmall),
          const SizedBox(height: 12),
          for (final g in groups)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(g.first.exerciseName, style: t.titleMedium),
                  const SizedBox(height: 2),
                  Text(setsLine(g), style: t.bodyMedium?.copyWith(color: BColors.muted)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: BColors.danger),
            onPressed: () async {
              final ok = await _confirm(context, 'Delete this workout?', 'Its sets are removed from your history.');
              if (!ok) return;
              await ref.read(repoProvider).discardSession(summary.clientId);
              if (context.mounted) Navigator.pop(context);
            },
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete workout'),
          ),
        ],
      ),
    );
  }
}

/// Sets grouped by exercise, in the order each exercise was first logged.
List<List<WorkoutSet>> groupByExercise(List<WorkoutSet> sets) {
  final by = <String, List<WorkoutSet>>{};
  for (final s in sets) {
    (by[s.exerciseId] ??= []).add(s);
  }
  return by.values.toList();
}

Future<bool> _confirm(BuildContext context, String title, String body) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: BColors.danger),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ??
    false;

// ---------------------------------------------------------------- active workout

class _ActiveWorkout extends ConsumerStatefulWidget {
  const _ActiveWorkout({required this.session});
  final WorkoutSession session;

  @override
  ConsumerState<_ActiveWorkout> createState() => _ActiveWorkoutState();
}

class _ActiveWorkoutState extends ConsumerState<_ActiveWorkout> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  Future<void> _addExercise() async {
    final ex = await showExercisePicker(context);
    if (ex == null || !mounted) return;
    await showSetSheet(context, sessionClientId: widget.session.clientId, exercise: ex);
  }

  Future<void> _finish(List<WorkoutSet> sets) async {
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(repoProvider).finishSession(widget.session.clientId);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            sets.isEmpty
                ? 'Empty workout discarded'
                : 'Workout saved · ${countLabel(sets.length, 'set')} · ${_int.format(workingVolume(sets))} kg',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final id = widget.session.clientId;
    final sets = ref.watch(sessionSetsProvider(id)).value ?? const <WorkoutSet>[];
    final elapsed = DateTime.now().difference(parseIst(widget.session.startedAt));
    final groups = groupByExercise(sets);
    final lastSetAt = sets.isEmpty ? null : DateTime.fromMicrosecondsSinceEpoch(sets.map((s) => s.seq).reduce(max));
    final rest = lastSetAt == null ? null : DateTime.now().difference(lastSetAt);

    return Column(
      children: [
        Expanded(
          child: MaxWidth(
            child: ListView(
              key: const Key('active-workout'),
              padding: pagePadding(context),
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Workout', style: t.headlineMedium)),
                    const SyncBadge(),
                    PopupMenuButton<String>(
                      key: const Key('workout-menu'),
                      icon: const Icon(Icons.more_vert),
                      onSelected: (v) async {
                        if (v != 'discard') return;
                        final ok = await _confirm(
                          context,
                          'Discard this workout?',
                          'All sets logged so far are removed.',
                        );
                        if (ok) await ref.read(repoProvider).discardSession(id);
                      },
                      itemBuilder: (_) => const [PopupMenuItem(value: 'discard', child: Text('Discard workout'))],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TileRow(
                  children: [
                    StatTile(
                      value: elapsed > maxPlausibleSession ? '6h+' : fmtDuration(elapsed),
                      label: elapsed > maxPlausibleSession ? 'left open? finish it' : 'elapsed',
                    ),
                    StatTile(value: '${sets.length}', label: sets.length == 1 ? 'set' : 'sets'),
                    StatTile(value: _int.format(workingVolume(sets)), label: 'kg volume'),
                  ],
                ),
                if (rest != null && rest.inSeconds >= 0 && rest.inMinutes < 30) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 16, color: BColors.lime),
                      const SizedBox(width: 6),
                      Text('Rest ${fmtDuration(rest)}', style: t.bodyMedium?.copyWith(color: BColors.lime)),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                if (groups.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Add your first exercise. Your last weights are filled in for you.',
                      style: t.bodyMedium?.copyWith(color: BColors.muted),
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final g in groups)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: _ExerciseBlock(sessionClientId: id, sets: g),
                  ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  key: const Key('add-exercise'),
                  onPressed: _addExercise,
                  icon: const Icon(Icons.add),
                  label: const Text('Add exercise'),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: MaxWidth(
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('finish-workout'),
                onPressed: () => _finish(sets),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Finish workout'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

int max(int a, int b) => a > b ? a : b;

class _ExerciseBlock extends ConsumerWidget {
  const _ExerciseBlock({required this.sessionClientId, required this.sets});
  final String sessionClientId;
  final List<WorkoutSet> sets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final first = sets.first;
    final repo = ref.read(repoProvider);
    final ex = Exercise(id: first.exerciseId, name: first.exerciseName, muscleGroup: '');
    return BCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(first.exerciseName, style: t.titleMedium),
          FutureBuilder<List<WorkoutSet>>(
            future: repo.lastTime(first.exerciseId, excludingSession: sessionClientId),
            builder: (context, snap) {
              final last = snap.data ?? const [];
              if (last.isEmpty) return const SizedBox(height: 6);
              return Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 6),
                child: Text('Last time: ${setsLine(last)}', style: t.bodySmall),
              );
            },
          ),
          for (var i = 0; i < sets.length; i++)
            _SetRow(
              index: i + 1,
              set: sets[i],
              onTap: () => showSetSheet(context, sessionClientId: sessionClientId, exercise: ex, editing: sets[i]),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => showSetSheet(context, sessionClientId: sessionClientId, exercise: ex),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add set'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({required this.index, required this.set, required this.onTap});
  final int index;
  final WorkoutSet set;
  final VoidCallback onTap;

  static const _typeLabel = {'warmup': 'Warm-up', 'drop': 'Drop', 'failure': 'Failure'};

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final label = _typeLabel[set.setType];
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text('$index', style: t.bodyMedium?.copyWith(color: BColors.muted)),
            ),
            Expanded(
              child: Text(
                '${set.reps} reps × ${fmtKg(set.weightKg)} kg',
                style: t.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: set.setType == 'warmup' ? BColors.muted : BColors.text,
                ),
              ),
            ),
            if (label != null) Pill(label, dense: true, tone: PillTone.outline),
            if (set.syncError != null) ...[
              const SizedBox(width: 6),
              Tooltip(
                message: set.syncError!,
                child: const Icon(Icons.error_outline, size: 18, color: BColors.danger),
              ),
            ],
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: BColors.muted, size: 20),
          ],
        ),
      ),
    );
  }
}
