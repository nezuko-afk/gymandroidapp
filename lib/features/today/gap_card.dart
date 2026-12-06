import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/appetite.dart';
import '../../core/clock.dart';
import '../../core/theme.dart';
import '../../data/db.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../../widgets/widgets.dart';

/// "Close the gap": what is left today, split into small plates, with a 1–5 hunger check-in
/// and a few calorie-dense (or liquid) add-ons. Rules only, all on the phone.
class GapCard extends ConsumerWidget {
  const GapCard({super.key, required this.date, required this.left, required this.slots, required this.slotId});

  final String date;
  final double left;
  final List<Slot> slots;
  final String? slotId;

  static const minLeft = 150.0;

  static String qtyLabel(Pick p) {
    final q = p.qty == p.qty.roundToDouble() ? '${p.qty.round()}' : p.qty.toStringAsFixed(1);
    return '$q ${p.unit} ${p.name}';
  }

  Future<void> _add(BuildContext context, WidgetRef ref, Pick p, List<Food> foods) async {
    final food = foods.where((f) => f.id == p.foodId).firstOrNull;
    if (food == null) return;
    final repo = ref.read(repoProvider);
    final messenger = ScaffoldMessenger.of(context);
    final id = await repo.addLog(food: food, date: date, slotId: slotId, unit: p.unit, qty: p.qty, grams: p.grams);
    ref.read(syncProvider.notifier).schedule(const Duration(seconds: 1));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Added ${qtyLabel(p)}'),
          action: SnackBarAction(label: 'Undo', onPressed: () => repo.deleteLog(id)),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (left < minLeft) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    final hunger = ref.watch(hungerProvider);
    final foods = ref.watch(suggestionFoodsProvider).value ?? const <Food>[];
    final comfortable = ref.watch(comfortableMealProvider).value ?? 600;
    final logged = ref.watch(dayLogsProvider(date)).value ?? const <MealLog>[];

    final now = Ist.minutesOfDay();
    final ahead = slots.where((s) => Ist.hhmmToMinutes(s.timeHhmm) > now).length;
    final split = plateSplit(left: left, slotsLeft: ahead, comfortable: comfortable);
    final picks = suggest(
      foods: [
        for (final f in foods)
          (
            id: f.id,
            name: f.name,
            liquid: f.isLiquid,
            kcal100: f.kcal100,
            units: [for (final u in f.units) (unit: u.unit, grams: u.grams)],
          ),
      ],
      left: left,
      hunger: hunger,
      loggedToday: {for (final l in logged) l.foodId},
    );

    final plan = ahead == 0
        ? 'no meals left today, so a snack and a drink can close part of it'
        : split.extra > 0
        ? '${split.plates} plates of about ${split.perPlate} kcal (${split.extra} small extra '
              '${split.extra == 1 ? 'snack' : 'snacks'})'
        : '${split.plates} ${split.plates == 1 ? 'meal' : 'meals'} to go, about ${split.perPlate} kcal each';

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: BCard(
        key: const Key('gap-card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Close the gap', style: t.titleMedium),
            const SizedBox(height: 2),
            Text('${left.round()} kcal left · $plan', style: t.bodySmall),
            const SizedBox(height: 12),
            Text('How hungry are you?', style: t.bodySmall),
            const SizedBox(height: 6),
            Row(
              children: [
                for (var i = 1; i <= 5; i++) ...[
                  Expanded(
                    child: _HungerChip(
                      key: Key('hunger-$i'),
                      level: i,
                      selected: hunger == i,
                      onTap: () => ref.read(hungerProvider.notifier).set(hunger == i ? null : i),
                    ),
                  ),
                  if (i < 5) const SizedBox(width: 6),
                ],
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: Text('Not at all', style: t.bodySmall)),
                  Flexible(
                    child: Text('Starving', style: t.bodySmall, textAlign: TextAlign.end),
                  ),
                ],
              ),
            ),
            if (picks.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(hunger != null && hunger <= 2 ? 'Easy to drink or sip' : 'Easy extras to add', style: t.labelLarge),
              for (final p in picks)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: qtyLabel(p),
                            children: [TextSpan(text: '  ${p.kcal.round()} kcal', style: t.bodySmall)],
                          ),
                        ),
                      ),
                      AddButton(
                        key: Key('gap-add-${p.name}'),
                        onTap: () => _add(context, ref, p, foods),
                        tooltip: 'Add ${p.name}',
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HungerChip extends StatelessWidget {
  const _HungerChip({super.key, required this.level, required this.selected, required this.onTap});
  final int level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: 'Hunger $level of 5',
    child: InkWell(
      borderRadius: BorderRadius.circular(BRadius.pill),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(BRadius.pill),
          color: selected ? BColors.lime : BColors.surfaceHigh,
        ),
        child: Text(
          '$level',
          style: TextStyle(fontWeight: FontWeight.w700, color: selected ? BColors.limeInk : BColors.text),
        ),
      ),
    ),
  );
}
