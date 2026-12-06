import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/nutrition.dart';
import '../../core/templates.dart';
import '../../core/theme.dart';
import '../../data/db.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';

/// "My meals": add a saved meal to a slot, save this slot as a new meal, or delete one.
Future<void> showMealsSheet(
  BuildContext context, {
  required String date,
  required String slotId,
  required String slotName,
  required List<MealLog> items,
}) {
  // A floating snackbar (e.g. the Undo for a repeat) would otherwise sit on top of the sheet.
  ScaffoldMessenger.of(context).clearSnackBars();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (_) => _MealsSheet(date: date, slotId: slotId, slotName: slotName, items: items),
  );
}

class _MealsSheet extends ConsumerStatefulWidget {
  const _MealsSheet({required this.date, required this.slotId, required this.slotName, required this.items});
  final String date, slotId, slotName;
  final List<MealLog> items;

  @override
  ConsumerState<_MealsSheet> createState() => _MealsSheetState();
}

class _MealsSheetState extends ConsumerState<_MealsSheet> {
  final _name = TextEditingController();
  bool _naming = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    await ref.read(repoProvider).saveTemplate(name, widget.items);
    if (!mounted) return;
    setState(() {
      _naming = false;
      _name.clear();
    });
  }

  Future<void> _add(MealTemplate t) async {
    final repo = ref.read(repoProvider);
    final messenger = ScaffoldMessenger.of(context);
    final ids = await repo.applyTemplate(t, date: widget.date, slotId: widget.slotId);
    ref.read(syncProvider.notifier).schedule(const Duration(seconds: 1));
    if (mounted) Navigator.pop(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Added ${t.name} (${countLabel(ids.length, 'item')})'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              for (final id in ids) {
                await repo.deleteLog(id);
              }
            },
          ),
        ),
      );
  }

  Future<void> _delete(MealTemplate t) async {
    final repo = ref.read(repoProvider);
    await repo.deleteTemplate(t.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted ${t.name}'),
          action: SnackBarAction(label: 'Undo', onPressed: () => repo.restoreTemplate(t)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final templates = ref.watch(templatesProvider).value ?? const <MealTemplate>[];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('My meals', style: t.titleLarge),
          const SizedBox(height: 4),
          Text('Add ${widget.slotName.toLowerCase()} in one tap.', style: t.bodySmall),
          const SizedBox(height: 14),
          if (widget.items.isNotEmpty)
            _naming
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        key: const Key('template-name'),
                        controller: _name,
                        autofocus: true,
                        maxLength: 40,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: 'Name this meal',
                          hintText: 'e.g. My usual ${widget.slotName.toLowerCase()}',
                        ),
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _save(),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('save-template'),
                          onPressed: _name.text.trim().isEmpty ? null : _save,
                          child: const Text('Save'),
                        ),
                      ),
                    ],
                  )
                : SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      key: const Key('new-template'),
                      onPressed: () => setState(() => _naming = true),
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: Text('Save this ${widget.slotName.toLowerCase()} as a meal'),
                    ),
                  ),
          SectionHeader('Saved', trailing: templates.isEmpty ? null : Text('${templates.length}')),
          if (templates.isEmpty)
            Text(
              widget.items.isEmpty
                  ? 'Log a meal, then save it here to reuse it with one tap.'
                  : 'Nothing saved yet. Save this meal to reuse it.',
              style: t.bodyMedium?.copyWith(color: BColors.muted),
            ),
          for (final m in templates) _row(m, t),
        ],
      ),
    );
  }

  Widget _row(MealTemplate m, TextTheme t) {
    final items = decodeItems(m.itemsJson);
    final kcal = items.fold<double>(0, (a, i) => a + i.kcal);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BCard(
        key: Key('meal-${m.name}'),
        onTap: () => _add(m),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.name, style: t.titleSmall),
                  Text(
                    '${countLabel(items.length, 'item')} · ${kcal.round()} kcal · ${items.map((i) => i.foodName).take(3).join(', ')}',
                    style: t.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Delete ${m.name}',
              onPressed: () => _delete(m),
              icon: const Icon(Icons.delete_outline, color: BColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
