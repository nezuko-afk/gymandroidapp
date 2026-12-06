import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/db.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';
import 'train_screen.dart' show fmtKg, setsLine;

// ---------------------------------------------------------------- exercise picker

Future<Exercise?> showExercisePicker(BuildContext context) => showModalBottomSheet<Exercise>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (_) => const FractionallySizedBox(heightFactor: 0.92, child: _ExercisePicker()),
);

class _ExercisePicker extends ConsumerStatefulWidget {
  const _ExercisePicker();

  @override
  ConsumerState<_ExercisePicker> createState() => _ExercisePickerState();
}

class _ExercisePickerState extends ConsumerState<_ExercisePicker> {
  String _q = '';
  String? _group;

  static String _equip(String q) => q.replaceAll('ez_bar', 'EZ bar').replaceAll('_', ' ');

  static String _title(String g) => g.isEmpty ? 'Other' : '${g[0].toUpperCase()}${g.substring(1)}';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final all = ref.watch(exercisesProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add exercise', style: t.titleLarge),
          const SizedBox(height: 12),
          TextField(
            key: const Key('exercise-search'),
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search exercises'),
            onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
          ),
          const SizedBox(height: 10),
          switch (all) {
            AsyncData(:final value) => Expanded(child: _list(value, t)),
            AsyncError() => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Couldn\'t load exercises. Connect once to download the list; it works offline after.'),
                  TextButton(onPressed: () => ref.invalidate(exercisesProvider), child: const Text('Retry')),
                ],
              ),
            ),
            _ => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          },
        ],
      ),
    );
  }

  Widget _list(List<Exercise> all, TextTheme t) {
    final groups = {for (final e in all) e.muscleGroup}.toList()..sort();
    final shown = all
        .where((e) => _group == null || e.muscleGroup == _group)
        .where((e) => _q.isEmpty || e.name.toLowerCase().contains(_q) || e.muscleGroup.contains(_q))
        .toList();
    return Column(
      children: [
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Pill(
                  'All',
                  dense: true,
                  tone: _group == null ? PillTone.lime : PillTone.muted,
                  onTap: () => setState(() => _group = null),
                ),
              ),
              for (final g in groups)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Pill(
                    _title(g),
                    dense: true,
                    tone: _group == g ? PillTone.lime : PillTone.muted,
                    onTap: () => setState(() => _group = _group == g ? null : g),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: shown.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('No exercise matches "$_q".', style: t.bodyMedium?.copyWith(color: BColors.muted)),
                )
              : ListView.builder(
                  itemCount: shown.length,
                  itemBuilder: (_, i) {
                    final e = shown[i];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      title: Text(e.name),
                      subtitle: Text(
                        [_title(e.muscleGroup), if (e.equipment != null) _equip(e.equipment!)].join(' · '),
                      ),
                      trailing: const Icon(Icons.add_circle_outline, color: BColors.lime),
                      onTap: () => Navigator.pop(context, e),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- set entry

Future<void> showSetSheet(
  BuildContext context, {
  required String sessionClientId,
  required Exercise exercise,
  WorkoutSet? editing,
}) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (_) => _SetSheet(sessionClientId: sessionClientId, exercise: exercise, editing: editing),
);

class _SetSheet extends ConsumerStatefulWidget {
  const _SetSheet({required this.sessionClientId, required this.exercise, this.editing});
  final String sessionClientId;
  final Exercise exercise;
  final WorkoutSet? editing;

  @override
  ConsumerState<_SetSheet> createState() => _SetSheetState();
}

class _SetSheetState extends ConsumerState<_SetSheet> {
  final _reps = TextEditingController();
  final _kg = TextEditingController();
  String _type = 'normal';
  List<WorkoutSet> _last = const [];
  bool _ready = false;

  static const _types = {'normal': 'Normal', 'warmup': 'Warm-up', 'drop': 'Drop', 'failure': 'Failure'};

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    final repo = ref.read(repoProvider);
    final last = await repo.lastTime(widget.exercise.id, excludingSession: widget.sessionClientId);
    var reps = 10;
    var kg = 0.0;
    final e = widget.editing;
    if (e != null) {
      reps = e.reps;
      kg = e.weightKg;
      _type = e.setType;
    } else {
      // Same exercise earlier in this session, else last session's first working set.
      final here = (await ref.read(repoProvider).db.setsOf(widget.sessionClientId))
          .where((s) => s.exerciseId == widget.exercise.id && s.setType != 'warmup')
          .toList();
      final working = last.where((s) => s.setType != 'warmup').toList();
      final src = here.isNotEmpty ? here.last : (working.isNotEmpty ? working.first : null);
      if (src != null) {
        reps = src.reps;
        kg = src.weightKg;
      }
    }
    if (!mounted) return;
    setState(() {
      _last = last;
      _reps.text = '$reps';
      _kg.text = fmtKg(kg);
      _ready = true;
    });
  }

  @override
  void dispose() {
    _reps.dispose();
    _kg.dispose();
    super.dispose();
  }

  int? get _repsVal {
    final v = int.tryParse(_reps.text.trim());
    return v != null && v >= 0 && v <= 1000 ? v : null;
  }

  double? get _kgVal {
    final v = double.tryParse(_kg.text.trim().replaceAll(',', '.'));
    return v != null && v >= 0 && v <= 1000 ? v : null;
  }

  void _bumpReps(int d) {
    final v = ((_repsVal ?? 0) + d).clamp(0, 1000);
    setState(() => _reps.text = '$v');
  }

  void _bumpKg(double d) {
    final v = ((_kgVal ?? 0) + d).clamp(0, 1000).toDouble();
    setState(() => _kg.text = fmtKg(v));
  }

  Future<void> _save() async {
    final reps = _repsVal, kg = _kgVal;
    if (reps == null || kg == null) return;
    final repo = ref.read(repoProvider);
    final e = widget.editing;
    if (e == null) {
      await repo.addSet(
        sessionClientId: widget.sessionClientId,
        exercise: widget.exercise,
        reps: reps,
        weightKg: kg,
        setType: _type,
      );
    } else {
      await repo.updateSet(e, reps: reps, weightKg: kg, setType: _type);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final e = widget.editing!;
    final repo = ref.read(repoProvider);
    final messenger = ScaffoldMessenger.of(context);
    await repo.deleteSet(e);
    if (mounted) Navigator.pop(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed set · ${e.reps}×${fmtKg(e.weightKg)} kg'),
          action: SnackBarAction(label: 'Undo', onPressed: () => repo.restoreSet(e)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final valid = _repsVal != null && _kgVal != null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: !_ready
          ? const SizedBox(height: 240, child: Center(child: CircularProgressIndicator()))
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.exercise.name, style: t.titleLarge),
                const SizedBox(height: 4),
                Text(
                  _last.isEmpty ? 'First time logging this one.' : 'Last time: ${setsLine(_last)}',
                  style: t.bodySmall,
                ),
                const SizedBox(height: 18),
                _Stepper(
                  label: 'Reps',
                  fieldKey: const Key('reps-field'),
                  controller: _reps,
                  decimal: false,
                  onMinus: () => _bumpReps(-1),
                  onPlus: () => _bumpReps(1),
                  onChanged: () => setState(() {}),
                ),
                const SizedBox(height: 12),
                _Stepper(
                  label: 'Weight (kg)',
                  fieldKey: const Key('kg-field'),
                  controller: _kg,
                  decimal: true,
                  onMinus: () => _bumpKg(-2.5),
                  onPlus: () => _bumpKg(2.5),
                  onChanged: () => setState(() {}),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in _types.entries)
                      Pill(
                        e.value,
                        dense: true,
                        tone: _type == e.key ? PillTone.lime : PillTone.muted,
                        onTap: () => setState(() => _type = e.key),
                      ),
                  ],
                ),
                if (_type == 'warmup') ...[
                  const SizedBox(height: 6),
                  Text('Warm-up sets are kept out of your volume.', style: t.bodySmall),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('save-set'),
                    onPressed: valid ? _save : null,
                    child: Text(widget.editing == null ? 'Log set' : 'Save'),
                  ),
                ),
                if (widget.editing != null)
                  Center(
                    child: TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: BColors.danger),
                      onPressed: _delete,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Remove set'),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.fieldKey,
    required this.controller,
    required this.decimal,
    required this.onMinus,
    required this.onPlus,
    required this.onChanged,
  });
  final String label;
  final Key fieldKey;
  final TextEditingController controller;
  final bool decimal;
  final VoidCallback onMinus, onPlus, onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(flex: 2, child: Text(label, style: Theme.of(context).textTheme.titleSmall)),
      IconButton.filledTonal(onPressed: onMinus, icon: const Icon(Icons.remove), tooltip: 'Less'),
      const SizedBox(width: 8),
      SizedBox(
        width: 92,
        child: TextField(
          key: fieldKey,
          controller: controller,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          inputFormatters: [FilteringTextInputFormatter.allow(decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'))],
          onChanged: (_) => onChanged(),
        ),
      ),
      const SizedBox(width: 8),
      IconButton.filledTonal(onPressed: onPlus, icon: const Icon(Icons.add), tooltip: 'More'),
    ],
  );
}
