import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/auth.dart';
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
                      : const Text('Sign in'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: busy ? null : () => showCreateAccountSheet(context),
                  child: const Text('Create account'),
                ),
                const SizedBox(height: 12),
                Text(
                  'Sign in with your email and password, or ask for a one-time code on the sign-in page.',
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

/// Name + email → Catalyst creates the account and emails a link to set a
/// password. Returns true once the request has gone through.
Future<bool?> showCreateAccountSheet(BuildContext context) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 520),
  builder: (_) => const _CreateAccount(),
);

class _CreateAccount extends ConsumerStatefulWidget {
  const _CreateAccount();

  @override
  ConsumerState<_CreateAccount> createState() => _CreateAccountState();
}

class _CreateAccountState extends ConsumerState<_CreateAccount> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _sentTo;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final parts = _name.text.trim().split(RegExp(r'\s+'));
    try {
      await ref
          .read(authProvider)
          .signUp(
            firstName: parts.first,
            lastName: parts.length > 1 ? parts.skip(1).join(' ') : null,
            email: _email.text.trim(),
          );
      if (mounted) setState(() => _sentTo = _email.text.trim());
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyAuthError(e, signUp: true).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final sent = _sentTo;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: sent != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.mark_email_read_outlined, color: BColors.lime, size: 40),
                const SizedBox(height: 12),
                Text('Check your email', style: t.titleLarge, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  'We sent a link to $sent. Open it to set your password, then come back and tap Sign in.',
                  style: t.bodyMedium?.copyWith(color: BColors.muted, height: 1.4),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Got it')),
              ],
            )
          : Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Create account', style: t.titleLarge),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _name,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Your name'),
                    validator: (v) => (v ?? '').trim().isEmpty ? 'Enter your name' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) => _emailRe.hasMatch((v ?? '').trim()) ? null : 'Enter a valid email',
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(_error!, style: const TextStyle(color: BColors.danger)),
                    ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: BColors.limeInk),
                          )
                        : const Text('Create account'),
                  ),
                ],
              ),
            ),
    );
  }
}
