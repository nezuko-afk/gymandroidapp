import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/api.dart';
import '../../data/gym.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';

/// Runs a gym call, shows the server's plain-English error if it fails. True on success.
Future<bool> _guard(BuildContext context, Future<void> Function() call, {String? done}) async {
  final messenger = ScaffoldMessenger.of(context)..clearSnackBars();
  try {
    await call();
    if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
    return true;
  } on ApiException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.isOffline ? 'You need to be online for this.' : e.message)));
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text('Something went wrong. Please try again.')));
  }
  return false;
}

void _snack(BuildContext c, SnackBar s) => ScaffoldMessenger.of(c)
  ..clearSnackBars()
  ..showSnackBar(s);

String _when(Object? at) {
  final s = '${at ?? ''}';
  return s.length >= 16 ? s.substring(0, 16) : s;
}

class GymScreen extends ConsumerStatefulWidget {
  const GymScreen({super.key});
  @override
  ConsumerState<GymScreen> createState() => _GymScreenState();
}

class _GymScreenState extends ConsumerState<GymScreen> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final gyms = ref.watch(gymsProvider);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding(context),
          children: [
            Row(
              children: [
                IconButton(
                  key: const Key('gym-back'),
                  tooltip: 'Back',
                  onPressed: () => context.canPop() ? context.pop() : context.go('/profile'),
                  icon: const Icon(Icons.arrow_back),
                ),
                Text('Gym', style: t.headlineMedium),
              ],
            ),
            const SizedBox(height: 12),
            gyms.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => BCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e is ApiException && e.isOffline
                          ? 'You need to be online to see your gym.'
                          : "Couldn't load your gym. Please try again.",
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(onPressed: () => ref.invalidate(gymsProvider), child: const Text('Try again')),
                  ],
                ),
              ),
              data: (list) {
                final gym = list.isEmpty ? null : list.firstWhere((g) => g.gymId == _picked, orElse: () => list.first);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (list.length > 1) ...[
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final g in list)
                            Pill(
                              g.name,
                              tone: g.gymId == gym!.gymId ? PillTone.lime : PillTone.outline,
                              onTap: () => setState(() => _picked = g.gymId),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (gym == null)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                          "You're not in a gym yet. Join one with an invitation, or set up your own.",
                          style: TextStyle(color: BColors.muted),
                        ),
                      )
                    else
                      _GymView(key: ValueKey(gym.gymId), gym: gym),
                    _JoinCreate(initiallyOpen: gym == null),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- join / create

class _JoinCreate extends ConsumerStatefulWidget {
  const _JoinCreate({required this.initiallyOpen});
  final bool initiallyOpen;
  @override
  ConsumerState<_JoinCreate> createState() => _JoinCreateState();
}

class _JoinCreateState extends ConsumerState<_JoinCreate> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<bool?> _askConsent() => showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Share your health data with the gym admin?'),
      content: const Text(
        'This covers your weight, photos, food and workout logs. Your own trainers can always see them; '
        'the admin can only see them while this is on. Housekeeping and front-desk staff never can. '
        'You can change this any time in the Gym screen.',
      ),
      actions: [
        TextButton(
          key: const Key('consent-no'),
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Not now'),
        ),
        FilledButton(
          key: const Key('consent-yes'),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Allow'),
        ),
      ],
    ),
  );

  Future<void> _join() async {
    final text = _code.text.trim();
    if (text.length < 20) {
      _snack(context, const SnackBar(content: Text('Paste the invitation link or code you were sent.')));
      return;
    }
    final api = ref.read(gymApiProvider);
    setState(() => _busy = true);
    try {
      try {
        await api.accept(text);
      } on ApiException catch (e) {
        // A member invitation needs the health-data choice first.
        if (e.status == 400 && e.message.contains('health_consent')) {
          final choice = await _askConsent();
          if (choice == null) return;
          await api.accept(text, healthConsent: choice);
        } else {
          rethrow;
        }
      }
      _code.clear();
      ref.invalidate(gymsProvider);
      if (mounted) _snack(context, SnackBar(content: Text("You've joined the gym.")));
    } on ApiException catch (e) {
      if (mounted) {
        final msg = switch (e.status) {
          404 => "That invitation wasn't found. Check the link and try again.",
          410 => 'That invitation was already used, revoked or has expired. Ask the gym for a new one.',
          _ => e.isOffline ? 'You need to be online to join.' : e.message,
        };
        _snack(context, SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    if (name.length < 2) {
      _snack(context, SnackBar(content: Text('Enter your gym name.')));
      return;
    }
    setState(() => _busy = true);
    final ok = await _guard(
      context,
      () => ref.read(gymApiProvider).create(name),
      done: 'Gym created. You are its admin.',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _name.clear();
      ref.invalidate(gymsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: const Key('join-create'),
        initiallyExpanded: widget.initiallyOpen,
        tilePadding: EdgeInsets.zero,
        title: Text(widget.initiallyOpen ? 'Get started' : 'Join or set up another gym'),
        children: [
          BCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Join with an invitation', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text('Paste the link or code the gym sent you.', style: TextStyle(color: BColors.muted)),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('join-input'),
                  controller: _code,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Invitation link or code'),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  key: const Key('join-btn'),
                  onPressed: _busy ? null : _join,
                  child: const Text('Join gym'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          BCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Set up your gym', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text(
                  "You'll be its admin and can invite trainers, staff and members.",
                  style: TextStyle(color: BColors.muted),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('gym-name'),
                  controller: _name,
                  maxLength: 80,
                  decoration: const InputDecoration(hintText: 'Gym name', counterText: ''),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  key: const Key('create-gym'),
                  onPressed: _busy ? null : _create,
                  child: const Text('Create gym'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- one gym

class _GymView extends ConsumerWidget {
  const _GymView({super.key, required this.gym});
  final GymInfo gym;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: BCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(gym.name, style: t.titleLarge, key: const Key('gym-title')),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [for (final r in gym.roles) Pill(roleLabel(r), tone: PillTone.lime, dense: true)],
                ),
              ],
            ),
          ),
        ),
        if (gym.isTrainee) _TraineeSection(gym: gym),
        if (gym.isAdmin) _AdminSection(gym: gym),
        if (gym.isTrainer) _TrainerSection(gym: gym),
        if (!gym.isTrainee && !gym.isAdmin && !gym.isTrainer)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
              'Your tasks and tools will appear here in an update soon.',
              style: TextStyle(color: BColors.muted),
            ),
          ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const Key('leave-gym'),
          icon: const Icon(Icons.logout),
          label: const Text('Leave this gym'),
          onPressed: () => _leave(context, ref),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final go = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Leave ${gym.name}?'),
        content: const Text(
          'Your roles and trainer links here will end, and the gym can no longer see your data. '
          'Your own BulkUp log stays with you. You can rejoin with a new invitation.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Stay')),
          FilledButton(
            key: const Key('leave-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (go != true || !context.mounted) return;
    final ok = await _guard(context, () => ref.read(gymApiProvider).leave(gym.gymId), done: 'You left ${gym.name}.');
    if (ok) ref.invalidate(gymsProvider);
  }
}

// ---------------------------------------------------------------- member (trainee)

class _TraineeSection extends ConsumerStatefulWidget {
  const _TraineeSection({required this.gym});
  final GymInfo gym;
  @override
  ConsumerState<_TraineeSection> createState() => _TraineeSectionState();
}

class _TraineeSectionState extends ConsumerState<_TraineeSection> {
  late Future<_TraineeData> _data = _load();

  Future<_TraineeData> _load() async {
    final api = ref.read(gymApiProvider);
    final g = widget.gym.gymId;
    final r = await (api.consent(g), api.assignments(g), api.trainers(g), api.audit(g, mine: true)).wait;
    return _TraineeData(r.$1, r.$2, r.$3, r.$4);
  }

  void _reload() => setState(() {
    _data = _load();
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_TraineeData>(
      future: _data,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: OutlinedButton(onPressed: _reload, child: const Text("Couldn't load. Try again")),
          );
        }
        final d = snap.data!;
        final api = ref.read(gymApiProvider);
        final g = widget.gym;
        final names = {for (final t in d.trainers) '${t['member_id']}': '${t['name']}'};
        final mine = d.assignments
            .where((a) => a['trainee_member_id'] == g.memberId && ['requested', 'approved'].contains(a['status']))
            .toList();
        final taken = {for (final a in mine) '${a['trainer_member_id']}'};
        final free = d.trainers.where((t) => !taken.contains('${t['member_id']}')).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader('Your health data'),
            BCard(
              child: SwitchListTile(
                key: const Key('consent-switch'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Let the gym admin see my health data'),
                subtitle: const Text(
                  'Weight, photos, food and workout logs. Your own trainers can always see them. '
                  'Housekeeping and front-desk staff never can.',
                ),
                value: d.consent,
                onChanged: (on) async {
                  if (await _guard(context, () => api.setConsent(g.gymId, on))) _reload();
                },
              ),
            ),
            const SectionHeader('Your trainers'),
            BCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (mine.isEmpty) const Text('No trainer yet.', style: TextStyle(color: BColors.muted)),
                  for (final a in mine)
                    Row(
                      children: [
                        Expanded(
                          child: Text(names['${a['trainer_member_id']}'] ?? 'Trainer', overflow: TextOverflow.ellipsis),
                        ),
                        Pill(
                          a['status'] == 'approved' ? 'Active' : 'Waiting for admin',
                          tone: a['status'] == 'approved' ? PillTone.olive : PillTone.muted,
                          dense: true,
                        ),
                        TextButton(
                          onPressed: () async {
                            if (await _guard(context, () => api.endAssignment(g.gymId, '${a['ROWID'] ?? a['id']}'))) {
                              _reload();
                            }
                          },
                          child: const Text('End'),
                        ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const Key('request-trainer'),
                    icon: const Icon(Icons.person_add_alt),
                    label: const Text('Request a trainer'),
                    onPressed: free.isEmpty
                        ? null
                        : () async {
                            final pick = await showModalBottomSheet<String>(
                              context: context,
                              builder: (_) => SafeArea(
                                child: ListView(
                                  shrinkWrap: true,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.all(16),
                                      child: Text('Choose a trainer', style: TextStyle(fontWeight: FontWeight.w700)),
                                    ),
                                    for (final t in free)
                                      ListTile(
                                        key: Key('trainer-${t['member_id']}'),
                                        title: Text('${t['name']}'),
                                        onTap: () => Navigator.pop(context, '${t['member_id']}'),
                                      ),
                                  ],
                                ),
                              ),
                            );
                            if (pick == null || !context.mounted) return;
                            final first = !mine.any((a) => a['status'] == 'approved');
                            final ok = await _guard(
                              context,
                              () => api.requestTrainer(g.gymId, trainer: pick, me: g.memberId),
                              done: first ? 'Trainer added.' : 'Request sent. The gym admin needs to approve it.',
                            );
                            if (ok) _reload();
                          },
                  ),
                  if (free.isEmpty && d.trainers.isNotEmpty == false)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'This gym has no trainers yet.',
                        style: TextStyle(color: BColors.muted, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
            const SectionHeader('Who looked at my data'),
            BCard(
              child: d.viewed.isEmpty
                  ? const Text('Nobody has viewed your data.', style: TextStyle(color: BColors.muted))
                  : Column(
                      children: [
                        for (final e in d.viewed.take(5))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Expanded(child: Text('Someone at the gym viewed your ${_what(e['detail'])}')),
                                Text(_when(e['at']), style: const TextStyle(color: BColors.muted, fontSize: 12)),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  String _what(Object? detail) {
    final s = '${detail ?? ''}';
    if (s.contains('checkins')) return 'check-ins';
    return 'health data';
  }
}

class _TraineeData {
  _TraineeData(this.consent, this.assignments, this.trainers, this.viewed);
  final bool consent;
  final List<Map<String, dynamic>> assignments, trainers, viewed;
}

// ---------------------------------------------------------------- admin

class _AdminSection extends ConsumerStatefulWidget {
  const _AdminSection({required this.gym});
  final GymInfo gym;
  @override
  ConsumerState<_AdminSection> createState() => _AdminSectionState();
}

class _AdminSectionState extends ConsumerState<_AdminSection> {
  late Future<_AdminData> _data = _load();
  String _role = 'TRAINER';
  String _sub = 'RECEPTION';

  static const _roles = ['TRAINER', 'TRAINEE', 'HOUSEKEEPING', 'SUPPORT_STAFF', 'HELPDESK', 'ADMIN'];

  Future<_AdminData> _load() async {
    final api = ref.read(gymApiProvider);
    final g = widget.gym.gymId;
    final r = await (api.invitations(g), api.members(g), api.assignments(g), api.audit(g)).wait;
    return _AdminData(r.$1, r.$2, r.$3, r.$4);
  }

  void _reload() => setState(() {
    _data = _load();
  });

  Future<void> _invite() async {
    final api = ref.read(gymApiProvider);
    Map<String, dynamic>? inv;
    final ok = await _guard(context, () async {
      inv = await api.invite(widget.gym.gymId, _role, subRole: _role == 'SUPPORT_STAFF' ? _sub : null);
    });
    if (!ok || inv == null || !mounted) return;
    _reload();
    final label = roleLabel(_role == 'SUPPORT_STAFF' ? 'SUPPORT_STAFF:$_sub' : _role);
    final message =
        "You're invited to join ${widget.gym.name} on BulkUp as $label.\n\n"
        'In BulkUp, open Profile → Gym → Join with an invitation, and paste this code:\n${inv!['token']}\n\n'
        'It works once and expires in 7 days.';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Invitation for $label', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: BColors.surfaceHigh, borderRadius: BorderRadius.circular(12)),
                child: SelectableText(message, key: const Key('invite-message')),
              ),
              const SizedBox(height: 6),
              const Text(
                "This code is shown once. Send it now — it can't be shown again.",
                style: TextStyle(color: BColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('invite-share'),
                icon: const Icon(Icons.share),
                label: const Text('Share'),
                onPressed: () => ref.read(shareTextProvider)(message),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.gym;
    final api = ref.read(gymApiProvider);
    return FutureBuilder<_AdminData>(
      future: _data,
      builder: (context, snap) {
        final children = <Widget>[
          const SectionHeader('Invite someone'),
          BCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final r in _roles)
                      Pill(
                        r == 'TRAINEE' ? 'Member' : roleLabel(r),
                        key: Key('role-$r'),
                        tone: _role == r ? PillTone.lime : PillTone.outline,
                        dense: true,
                        onTap: () => setState(() => _role = r),
                      ),
                  ],
                ),
                if (_role == 'SUPPORT_STAFF') ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final s in const ['RECEPTION', 'MAINTENANCE', 'NUTRITION_DESK'])
                        Pill(
                          roleLabel('SUPPORT_STAFF:$s'),
                          tone: _sub == s ? PillTone.olive : PillTone.outline,
                          dense: true,
                          onTap: () => setState(() => _sub = s),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('create-invite'),
                  icon: const Icon(Icons.link),
                  label: const Text('Create invitation'),
                  onPressed: _invite,
                ),
              ],
            ),
          ),
        ];
        if (snap.connectionState != ConnectionState.done) {
          children.add(
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        } else if (snap.hasError) {
          children.add(
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: OutlinedButton(onPressed: _reload, child: const Text("Couldn't load. Try again")),
            ),
          );
        } else {
          final d = snap.data!;
          final names = {
            for (final m in d.members) '${m['member_id']}': (m['name'] as String?) ?? 'Member ${m['member_id']}',
          };
          final open = d.invitations.where((i) => i['status'] == 'open').toList();
          final waiting = d.assignments.where((a) => a['status'] == 'requested').toList();
          children.addAll([
            if (open.isNotEmpty) ...[
              const SectionHeader('Open invitations'),
              BCard(
                child: Column(
                  children: [
                    for (final i in open)
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${roleLabel(i['sub_role'] != null ? '${i['role']}:${i['sub_role']}' : '${i['role']}')} · expires ${_when(i['expires_at'])}',
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              if (await _guard(
                                context,
                                () => api.revoke(g.gymId, '${i['id']}'),
                                done: 'Invitation revoked.',
                              )) {
                                _reload();
                              }
                            },
                            child: const Text('Revoke'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
            if (waiting.isNotEmpty) ...[
              const SectionHeader('Trainer requests'),
              BCard(
                child: Column(
                  children: [
                    for (final a in waiting)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${names['${a['trainee_member_id']}'] ?? 'Member'} → ${names['${a['trainer_member_id']}'] ?? 'Trainer'}',
                              ),
                            ),
                            TextButton(
                              key: Key('reject-${a['ROWID']}'),
                              onPressed: () async {
                                if (await _guard(context, () => api.decide(g.gymId, '${a['ROWID']}', false))) _reload();
                              },
                              child: const Text('Reject'),
                            ),
                            FilledButton(
                              key: Key('approve-${a['ROWID']}'),
                              onPressed: () async {
                                if (await _guard(
                                  context,
                                  () => api.decide(g.gymId, '${a['ROWID']}', true),
                                  done: 'Approved.',
                                )) {
                                  _reload();
                                }
                              },
                              child: const Text('Approve'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SectionHeader('People'),
            BCard(
              child: Column(
                children: [
                  for (final m in d.members)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              (m['name'] as String?) ?? 'Member ${m['member_id']}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (m['status'] != 'active')
                            const Pill('Archived', dense: true)
                          else
                            Flexible(
                              child: Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                alignment: WrapAlignment.end,
                                children: [
                                  for (final r in (m['roles'] as List? ?? const []))
                                    Pill(roleLabel('$r'), tone: PillTone.outline, dense: true),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SectionHeader('Activity log'),
            BCard(
              child: d.audit.isEmpty
                  ? const Text('Nothing yet.', style: TextStyle(color: BColors.muted))
                  : Column(
                      children: [
                        for (final e in d.audit.take(15))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${names['${e['actor_member_id']}'] ?? 'Someone'} ${actionLabel('${e['action']}')}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(_when(e['at']), style: const TextStyle(color: BColors.muted, fontSize: 12)),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
          ]);
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
      },
    );
  }
}

class _AdminData {
  _AdminData(this.invitations, this.members, this.assignments, this.audit);
  final List<Map<String, dynamic>> invitations, members, assignments, audit;
}

// ---------------------------------------------------------------- trainer

class _TrainerSection extends ConsumerStatefulWidget {
  const _TrainerSection({required this.gym});
  final GymInfo gym;
  @override
  ConsumerState<_TrainerSection> createState() => _TrainerSectionState();
}

class _TrainerSectionState extends ConsumerState<_TrainerSection> {
  late Future<List<Map<String, dynamic>>> _clients = ref.read(gymApiProvider).clients(widget.gym.gymId);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _clients,
      builder: (context, snap) {
        Widget body;
        if (snap.connectionState != ConnectionState.done) {
          body = const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (snap.hasError) {
          body = OutlinedButton(
            onPressed: () => setState(() {
              _clients = ref.read(gymApiProvider).clients(widget.gym.gymId);
            }),
            child: const Text("Couldn't load. Try again"),
          );
        } else if (snap.data!.isEmpty) {
          body = const Text(
            'No clients yet. They appear here once a member picks you and the request is approved.',
            style: TextStyle(color: BColors.muted),
          );
        } else {
          body = Column(
            children: [
              for (final c in snap.data!)
                ListTile(
                  key: Key('client-${c['member_id']}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text('${c['name']}'),
                  trailing: const Icon(Icons.chevron_right, color: BColors.muted),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ClientScreen(gym: widget.gym, memberId: '${c['member_id']}', name: '${c['name']}'),
                    ),
                  ),
                ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader('Your clients'),
            BCard(child: body),
          ],
        );
      },
    );
  }
}

/// One client's weekly check-ins, as seen by their approved trainer.
class ClientScreen extends ConsumerStatefulWidget {
  const ClientScreen({super.key, required this.gym, required this.memberId, required this.name});
  final GymInfo gym;
  final String memberId;
  final String name;
  @override
  ConsumerState<ClientScreen> createState() => _ClientScreenState();
}

class _ClientScreenState extends ConsumerState<ClientScreen> {
  late final Future<List<Map<String, dynamic>>> _data = ref
      .read(gymApiProvider)
      .clientCheckins(widget.gym.gymId, widget.memberId);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding(context),
          children: [
            Row(
              children: [
                IconButton(
                  key: const Key('client-back'),
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
                Expanded(
                  child: Text(widget.name, style: t.headlineMedium, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Each time you open this, the member can see that you looked.',
              style: TextStyle(color: BColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _data,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snap.hasError) {
                  final e = snap.error;
                  return BCard(
                    child: Text(
                      e is ApiException && e.isOffline
                          ? 'You need to be online to see this.'
                          : e is ApiException
                          ? e.message
                          : "Couldn't load. Please try again.",
                    ),
                  );
                }
                final rows = snap.data!;
                if (rows.isEmpty) {
                  return const BCard(
                    child: Text('No check-ins yet.', style: TextStyle(color: BColors.muted)),
                  );
                }
                final w = [for (final r in rows) double.tryParse('${r['weight_kg']}')].whereType<double>().toList();
                final change = w.length > 1 ? w.first - w.last : null; // rows are newest first
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (w.isNotEmpty)
                      BCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Latest', style: TextStyle(color: BColors.muted, fontSize: 12)),
                                  Text(
                                    '${w.first.toStringAsFixed(1)} kg',
                                    key: const Key('latest-weight'),
                                    style: t.titleLarge,
                                  ),
                                ],
                              ),
                            ),
                            if (change != null)
                              Text(
                                '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)} kg since first',
                                key: const Key('weight-change'),
                              ),
                          ],
                        ),
                      ),
                    const SectionHeader('Weekly check-ins'),
                    BCard(
                      child: Column(
                        children: [
                          for (final r in rows)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 96,
                                    child: Text('${r['week_start']}', style: const TextStyle(color: BColors.muted)),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${r['weight_kg']} kg'
                                          '${'${r['waist_cm'] ?? ''}'.isNotEmpty ? '  ·  waist ${r['waist_cm']} cm' : ''}',
                                        ),
                                        if ('${r['note'] ?? ''}'.isNotEmpty)
                                          Text(
                                            '${r['note']}',
                                            style: const TextStyle(color: BColors.muted, fontSize: 12),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
