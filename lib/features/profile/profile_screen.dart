import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/nutrition.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const _activity = {'light': 'Light', 'moderate': 'Moderate', 'high': 'High'};
  static const _goal = {'lean_bulk': 'Lean bulk', 'recomp': 'Recomp'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final me = ref.watch(meProvider).value;
    final p = (me?['profile'] as Map<String, dynamic>?) ?? const {};
    final tg = ref.watch(targetsProvider);
    final weight = me?['latest_weight_kg'];
    final pending = ref.watch(pendingCountProvider).value ?? 0;
    final email = ref.watch(currentEmailProvider).value;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding(context),
          children: [
            Text('Profile', style: t.headlineMedium),
            const SizedBox(height: 18),
            BCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: BColors.lime,
                    child: Text(
                      ((p['name'] as String?)?.trim().isNotEmpty ?? false)
                          ? (p['name'] as String).trim()[0].toUpperCase()
                          : 'B',
                      style: const TextStyle(color: BColors.limeInk, fontWeight: FontWeight.w800, fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (p['name'] as String?) ?? 'Athlete',
                          style: t.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (email != null && email.isNotEmpty)
                          Text(email, style: t.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Wrap(
                          runSpacing: 6,
                          spacing: 6,
                          children: [
                            Pill(_goal[p['goal']] ?? '—', tone: PillTone.lime, dense: true),
                            Pill(_activity[p['activity_level']] ?? '—', tone: PillTone.outline, dense: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TileRow(
              gap: 10,
              children: [
                StatTile(value: p['height_cm'] == null ? '—' : '${asInt(p['height_cm'])}', label: 'cm'),
                StatTile(value: weight == null ? '—' : trimNum(asDouble(weight)), label: 'kg'),
                StatTile(value: tg == null ? '—' : '${tg.kcal}', label: 'kcal target'),
              ],
            ),
            if (tg != null) ...[
              const SectionHeader('Daily macros'),
              BCard(
                child: Column(
                  children: [
                    _row('Protein', '${tg.protein} g'),
                    _row('Carbs', '${tg.carbs} g'),
                    _row('Fat', '${tg.fat} g'),
                  ],
                ),
              ),
            ],
            const SectionHeader('Gym'),
            BCard(
              key: const Key('open-gym'),
              onTap: () => context.push('/gym'),
              child: const Row(
                children: [
                  Icon(Icons.fitness_center, color: BColors.lime),
                  SizedBox(width: 12),
                  Expanded(child: Text('My gym · join, trainers, privacy')),
                  Icon(Icons.chevron_right, color: BColors.muted),
                ],
              ),
            ),
            const SectionHeader('Reminders'),
            BCard(
              child: SwitchListTile(
                key: const Key('meal-reminders'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Meal reminders'),
                subtitle: const Text("A nudge 30 minutes after a meal time if you haven't logged it."),
                value: ref.watch(remindersEnabledProvider),
                onChanged: (on) async {
                  final ok = await ref.read(remindersEnabledProvider.notifier).set(on);
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Allow notifications for BulkUp in your phone settings to get reminders.'),
                      ),
                    );
                  }
                },
              ),
            ),
            const SectionHeader('Data'),
            BCard(
              child: Column(
                children: [
                  _row('Entries waiting to sync', '$pending'),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final r = await ref.read(syncProvider.notifier).syncNow();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            r == null ? "Couldn't reach the server — will retry" : 'Synced ${r.pushed} entries',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.sync),
                    label: const Text('Sync now'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: BColors.danger),
              onPressed: () => _confirmSignOut(context, ref, pending),
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String a, String b) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(a, style: const TextStyle(color: BColors.muted)),
        ),
        const SizedBox(width: 8),
        Text(b, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref, int pending) async {
    if (pending > 0) await ref.read(syncProvider.notifier).syncNow();
    final still = await ref.read(repoProvider).db.pending(limit: 1);
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: BColors.surface,
        title: const Text('Sign out?'),
        content: Text(
          still.isEmpty
              ? 'Your log is saved to your account.'
              : "Some entries haven't synced yet and will be lost from this phone if you sign out now.",
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (ok == true) await ref.read(sessionProvider.notifier).signOut();
  }
}
