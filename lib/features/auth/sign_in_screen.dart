import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';

class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final busy = session.phase == Phase.loading;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: MaxWidth(
          maxWidth: 480,
          child: FillScroll(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Pill('Lean bulk', tone: PillTone.lime, dense: true),
                    Pill('Indian food', tone: PillTone.olive, dense: true),
                    Pill('Offline', tone: PillTone.muted, dense: true),
                  ],
                ),
                const Spacer(),
                const SizedBox(height: 32),
                Text(
                  'BulkUp',
                  style: t.bodySmall?.copyWith(color: BColors.lime, letterSpacing: 2, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Text(
                  'Eat enough.\nGrow every week.',
                  style: t.headlineMedium?.copyWith(
                    fontSize: MediaQuery.sizeOf(context).width < Breakpoints.compact ? 30 : 36,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Targets worked out for your body, meals in katori and roti — not grams — and a log that works without signal.',
                  style: t.bodyMedium?.copyWith(color: BColors.muted, height: 1.45),
                ),
                const SizedBox(height: 28),
                const Row(
                  children: [
                    Expanded(
                      child: StatTile(value: '+300', label: 'kcal surplus'),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: StatTile(value: '2.0g', label: 'protein / kg'),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: StatTile(value: '6', label: 'meal slots'),
                    ),
                  ],
                ),
                const Spacer(),
                const SizedBox(height: 32),
                if (session.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(session.error!, style: const TextStyle(color: BColors.danger)),
                  ),
                FilledButton(
                  onPressed: busy ? null : () => ref.read(sessionProvider.notifier).signIn(),
                  child: busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: BColors.limeInk),
                        )
                      : const Text('Continue with Google or email'),
                ),
                const SizedBox(height: 10),
                Text(
                  'Email sign-in uses a one-time code — no password.',
                  style: t.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
