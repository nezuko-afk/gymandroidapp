import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/nutrition.dart';
import '../../core/theme.dart';
import '../../data/api.dart';
import '../../data/db.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../../widgets/widgets.dart';

/// Search → pick → portion. Returns when the entry is saved locally.
Future<void> showAddFoodSheet(BuildContext context, {required String date, String? slotId}) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (_) => FractionallySizedBox(
    heightFactor: 0.92,
    child: _AddFoodFlow(date: date, slotId: slotId),
  ),
);

/// Edit an existing entry's portion or slot.
Future<void> showEditLogSheet(BuildContext context, MealLog log) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (_) => _EditLog(log: log),
);

class _AddFoodFlow extends ConsumerStatefulWidget {
  const _AddFoodFlow({required this.date, this.slotId});
  final String date;
  final String? slotId;

  @override
  ConsumerState<_AddFoodFlow> createState() => _AddFoodFlowState();
}

class _AddFoodFlowState extends ConsumerState<_AddFoodFlow> {
  final _q = TextEditingController();
  Timer? _debounce;
  List<Food> _results = const [];
  bool _searching = false;
  bool _denseOnly = false;
  String? _note;
  Food? _picked;

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(q));
  }

  Future<void> _search(String q) async {
    final repo = ref.read(repoProvider);
    if (q.trim().length < 2) {
      setState(() => _results = const []);
      return;
    }
    // Local cache first so offline search is instant.
    final local = await repo.searchLocal(q);
    if (!mounted || _q.text != q) return;
    setState(() {
      _results = _denseOnly ? local.where((f) => f.isDense).toList() : local;
      _searching = true;
      _note = null;
    });
    try {
      final remote = await repo.searchRemote(q, denseOnly: _denseOnly);
      if (!mounted || _q.text != q) return;
      setState(() => _results = remote);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _note = e.isOffline ? 'Offline — showing foods saved on this phone' : e.message);
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    if (picked != null) {
      return _PortionPicker(
        food: picked,
        initialSlotId: widget.slotId,
        onBack: () => setState(() => _picked = null),
        onSave: (unit, qty, grams, slotId) async {
          await ref
              .read(repoProvider)
              .addLog(food: picked, date: widget.date, slotId: slotId, unit: unit, qty: qty, grams: grams);
          if (context.mounted) Navigator.pop(context);
        },
      );
    }

    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add food', style: t.titleLarge),
          const SizedBox(height: 14),
          TextField(
            controller: _q,
            autofocus: true,
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search dal, roti, paneer, egg…',
              prefixIcon: const Icon(Icons.search, color: BColors.muted),
              suffixIcon: _searching
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill(
                'All',
                tone: _denseOnly ? PillTone.muted : PillTone.lime,
                dense: true,
                onTap: () {
                  setState(() => _denseOnly = false);
                  _search(_q.text);
                },
              ),
              Pill(
                'Calorie-dense',
                icon: Icons.bolt,
                tone: _denseOnly ? PillTone.lime : PillTone.muted,
                dense: true,
                onTap: () {
                  setState(() => _denseOnly = true);
                  _search(_q.text);
                },
              ),
            ],
          ),
          if (_note != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_note!, style: t.bodySmall),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: _results.isEmpty
                ? Center(
                    child: Text(
                      _q.text.trim().length < 2 ? 'Type at least 2 letters' : (_searching ? '' : 'No foods found'),
                      style: t.bodySmall,
                    ),
                  )
                : ListView.separated(
                    itemCount: _results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) =>
                        _FoodRow(food: _results[i], onTap: () => setState(() => _picked = _results[i])),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FoodRow extends StatelessWidget {
  const _FoodRow({required this.food, required this.onTap});
  final Food food;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final u = food.units.firstOrNull;
    final sub = u != null
        ? '1 ${u.unit} · ${food.macrosFor(u.grams).kcal.round()} kcal'
        : '100 g · ${food.kcal100.round()} kcal';
    return BCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  [if (food.nameLocal != null && food.nameLocal!.isNotEmpty) food.nameLocal!, sub].join(' · '),
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (food.isDense)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(Icons.bolt, color: BColors.lime, size: 18),
            ),
          // Same portion as the kcal on the left, so the two agree.
          Text('${trimNum(food.macrosFor(u?.grams ?? 100).protein)}g P', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

typedef _SaveFn = Future<void> Function(String unit, double qty, double grams, String? slotId);

class _PortionPicker extends ConsumerStatefulWidget {
  const _PortionPicker({
    required this.food,
    required this.onSave,
    this.onBack,
    this.initialSlotId,
    this.initialUnit,
    this.initialQty,
    this.saveLabel = 'Add to log',
    this.footer,
  });
  final Food food;
  final _SaveFn onSave;
  final VoidCallback? onBack;
  final String? initialSlotId;
  final String? initialUnit;
  final double? initialQty;
  final String saveLabel;
  final Widget? footer;

  @override
  ConsumerState<_PortionPicker> createState() => _PortionPickerState();
}

class _PortionPickerState extends ConsumerState<_PortionPicker> {
  late final List<UnitOption> _units = [...widget.food.units, const UnitOption('g', 1)];
  late UnitOption _unit = _units.firstWhere((u) => u.unit == widget.initialUnit, orElse: () => _units.first);
  late double _qty = widget.initialQty ?? (_unit.unit == 'g' ? 100 : 1);
  late String? _slotId = widget.initialSlotId;
  bool _saving = false;

  double get _step => _unit.unit == 'g' ? 10 : 0.5;
  double get _grams => _qty * _unit.grams;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final m = widget.food.macrosFor(_grams);
    final slots = ref.watch(slotsProvider).value ?? const [];

    // Scrolls when the sheet is taller than the screen (small phones,
    // landscape, large text).
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (widget.onBack != null) IconButton(onPressed: widget.onBack, icon: const Icon(Icons.arrow_back)),
              Expanded(child: Text(widget.food.name, style: t.titleLarge, maxLines: 2)),
            ],
          ),
          const SizedBox(height: 16),
          Text('Portion', style: t.bodySmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final u in _units)
                Pill(
                  u.unit == 'g' ? 'grams' : '${u.unit} · ${trimNum(u.grams)}g',
                  tone: u == _unit ? PillTone.lime : PillTone.outline,
                  dense: true,
                  onTap: () => setState(() {
                    _unit = u;
                    _qty = u.unit == 'g' ? 100 : 1;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 18),
          BCard(
            child: Row(
              children: [
                _round(Icons.remove, _qty - _step > 0 ? () => setState(() => _qty -= _step) : null),
                Expanded(
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(trimNum(_qty), style: t.headlineMedium),
                      ),
                      Text(
                        _unit.unit == 'g' ? 'grams' : '${unitFor(_qty, _unit.unit)} (${trimNum(_grams)} g)',
                        style: t.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                _round(Icons.add, () => setState(() => _qty += _step)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TileRow(
            children: [
              StatTile(value: '${m.kcal.round()}', label: 'kcal'),
              StatTile(value: '${trimNum(m.protein)}g', label: 'Protein'),
              StatTile(value: '${trimNum(m.carbs)}g', label: 'Carbs'),
              StatTile(value: '${trimNum(m.fat)}g', label: 'Fat'),
            ],
          ),
          if (slots.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('Meal', style: t.bodySmall),
            const SizedBox(height: 8),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(38),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: slots.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => Pill(
                  slots[i].name,
                  dense: true,
                  tone: slots[i].id == _slotId ? PillTone.lime : PillTone.muted,
                  onTap: () => setState(() => _slotId = slots[i].id),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving
                ? null
                : () async {
                    setState(() => _saving = true);
                    await widget.onSave(_unit.unit, _qty, _grams, _slotId);
                  },
            child: Text('${widget.saveLabel} · ${m.kcal.round()} kcal'),
          ),
          ?widget.footer,
        ],
      ),
    );
  }

  Widget _round(IconData icon, VoidCallback? onTap) => IconButton.filled(
    onPressed: onTap,
    style: IconButton.styleFrom(
      backgroundColor: BColors.surfaceHigh,
      foregroundColor: BColors.text,
      disabledBackgroundColor: BColors.surfaceHigh,
      minimumSize: const Size(48, 48),
    ),
    icon: Icon(icon),
  );
}

class _EditLog extends ConsumerWidget {
  const _EditLog({required this.log});
  final MealLog log;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(repoProvider);
    return FutureBuilder<Food?>(
      future: repo.foodById(log.foodId),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const SizedBox(height: 240, child: Center(child: CircularProgressIndicator()));
        }
        final food = snap.data;
        if (food == null) {
          return _DeleteOnly(log: log);
        }
        return _PortionPicker(
          food: food,
          footer: _deleteButton(context, repo),
          initialSlotId: log.slotId,
          initialUnit: log.unit,
          initialQty: log.qty ?? log.grams,
          saveLabel: 'Save',
          onSave: (unit, qty, grams, slotId) async {
            await repo.updateLog(log, unit: unit, qty: qty, grams: grams, slotId: slotId);
            if (context.mounted) Navigator.pop(context);
          },
        );
      },
    );
  }

  Widget _deleteButton(BuildContext context, Repository repo) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: BColors.danger),
      onPressed: () => _deleteWithUndo(context, repo, log),
      icon: const Icon(Icons.delete_outline),
      label: const Text('Remove entry'),
    ),
  );
}

class _DeleteOnly extends ConsumerWidget {
  const _DeleteOnly({required this.log});
  final MealLog log;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(log.foodName, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('Connect to the internet to change this portion.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => _deleteWithUndo(context, ref.read(repoProvider), log),
          icon: const Icon(Icons.delete_outline, color: BColors.danger),
          label: const Text('Remove entry'),
        ),
      ],
    ),
  );
}

/// Removes the entry, closes the sheet and offers Undo for a few seconds.
Future<void> _deleteWithUndo(BuildContext context, Repository repo, MealLog log) async {
  final messenger = ScaffoldMessenger.of(context);
  await repo.deleteLog(log.clientId);
  if (context.mounted) Navigator.pop(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('Removed ${log.foodName}'),
        action: SnackBarAction(label: 'Undo', onPressed: () => repo.restoreLog(log)),
      ),
    );
}
