import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/cookshare.dart';
import '../../core/theme.dart';
import '../../data/db.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';

/// "Share with the cook": tomorrow's menu from the person's usual meals, in the language they pick.
Future<void> showCookShareSheet(BuildContext context, List<Slot> slots) {
  ScaffoldMessenger.of(context).clearSnackBars();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (_) => _CookShareSheet(slots: slots),
  );
}

class _CookShareSheet extends ConsumerStatefulWidget {
  const _CookShareSheet({required this.slots});
  final List<Slot> slots;

  @override
  ConsumerState<_CookShareSheet> createState() => _CookShareSheetState();
}

class _CookShareSheetState extends ConsumerState<_CookShareSheet> {
  CookLang _lang = CookLang.en;
  List<MenuSlot>? _menu;
  late final String _tomorrow = Ist.date(Ist.now().add(const Duration(days: 1)));

  @override
  void initState() {
    super.initState();
    ref.read(repoProvider).usualMenu(widget.slots, _tomorrow).then((m) {
      if (mounted) setState(() => _menu = m);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final menu = _menu;
    final empty = menu != null && menu.every((s) => s.lines.isEmpty);
    final text = menu == null || empty
        ? ''
        : cookMenu(lang: _lang, dateLabel: DateFormat('EEE d MMM').format(Ist.parseDate(_tomorrow)), slots: menu);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Share with the cook', style: t.titleLarge),
            const SizedBox(height: 4),
            Text("Tomorrow's menu, from what you usually eat. Only food and portions are shared.", style: t.bodySmall),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final l in CookLang.values)
                  Pill(
                    l.label,
                    key: Key('lang-${l.name}'),
                    tone: _lang == l ? PillTone.lime : PillTone.muted,
                    onTap: () => setState(() => _lang = l),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (menu == null)
              const Center(
                child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
              )
            else if (empty)
              const Text('Log a few meals first. Then your usual meals can be shared from here.')
            else
              BCard(
                color: BColors.surfaceHigh,
                child: SelectableText(text, key: const Key('menu-preview')),
              ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('share-menu'),
                onPressed: text.isEmpty
                    ? null
                    : () async {
                        await ref.read(shareTextProvider)(text);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                icon: const Icon(Icons.ios_share),
                label: const Text('Share on WhatsApp'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
