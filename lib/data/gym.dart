import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';
import 'providers.dart';

/// A gym the signed-in person belongs to, with their roles in it.
class GymInfo {
  const GymInfo({required this.gymId, required this.name, required this.memberId, required this.roles});
  final String gymId;
  final String name;
  final String memberId;
  final List<String> roles;

  bool get isAdmin => roles.contains('ADMIN');
  bool get isTrainee => roles.contains('TRAINEE');
  bool get isTrainer => roles.contains('TRAINER');

  factory GymInfo.fromJson(Map<String, dynamic> j) => GymInfo(
    gymId: '${j['gym_id']}',
    name: (j['name'] as String?) ?? 'Gym',
    memberId: '${j['member_id']}',
    roles: [for (final r in (j['roles'] as List? ?? const [])) '$r'],
  );
}

/// Plain-English names for the fixed roles.
String roleLabel(String key) => switch (key) {
  'ADMIN' => 'Admin',
  'TRAINER' => 'Trainer',
  'TRAINEE' => 'Member',
  'HOUSEKEEPING' => 'Housekeeping',
  'HELPDESK' => 'Helpdesk',
  'SUPPORT_STAFF' => 'Support staff',
  'SUPPORT_STAFF:RECEPTION' => 'Reception',
  'SUPPORT_STAFF:MAINTENANCE' => 'Maintenance',
  'SUPPORT_STAFF:NUTRITION_DESK' => 'Nutrition desk',
  _ => key,
};

/// Gym calls. Every method throws [ApiException] with a message safe to show.
class GymApi {
  GymApi(this._api);
  final Api _api;

  List<Map<String, dynamic>> _list(dynamic r, String key) => [
    for (final e in ((r as Map)[key] as List? ?? const [])) Map<String, dynamic>.from(e as Map),
  ];

  Future<List<GymInfo>> myGyms() async => [for (final g in _list(await _api.get('/gyms'), 'gyms')) GymInfo.fromJson(g)];

  Future<void> create(String name) async => _api.post('/gyms', {'name': name});

  /// Pulls the token out of a pasted link, or takes the text as the token itself.
  static String tokenFrom(String pasted) {
    final t = pasted.trim();
    final m = RegExp(r'token=([A-Za-z0-9_\-]+)').firstMatch(t);
    return m != null ? m.group(1)! : t;
  }

  Future<void> accept(String pasted, {bool? healthConsent}) async =>
      _api.post('/invitations/accept', {'token': tokenFrom(pasted), 'health_consent': ?healthConsent});

  Future<Map<String, dynamic>> invite(String gymId, String role, {String? subRole}) async => Map<String, dynamic>.from(
    await _api.post('/gyms/$gymId/invitations', {'role': role, 'sub_role': ?subRole}) as Map,
  );

  Future<List<Map<String, dynamic>>> invitations(String g) async =>
      _list(await _api.get('/gyms/$g/invitations'), 'invitations');
  Future<void> revoke(String g, String id) async => _api.post('/gyms/$g/invitations/$id/revoke', {});
  Future<List<Map<String, dynamic>>> members(String g) async => _list(await _api.get('/gyms/$g/members'), 'members');
  Future<List<Map<String, dynamic>>> trainers(String g) async => _list(await _api.get('/gyms/$g/trainers'), 'trainers');
  Future<List<Map<String, dynamic>>> assignments(String g) async =>
      _list(await _api.get('/gyms/$g/assignments'), 'assignments');

  /// A trainer's approved clients (name only).
  Future<List<Map<String, dynamic>>> clients(String g) async => _list(await _api.get('/gyms/$g/clients'), 'clients');

  /// One client's check-ins. The server decides access and records the read.
  Future<List<Map<String, dynamic>>> clientCheckins(String g, String memberId) async =>
      _list(await _api.get('/gyms/$g/members/$memberId/checkins'), 'checkins');

  Future<void> requestTrainer(String g, {required String trainer, required String me}) async =>
      _api.post('/gyms/$g/assignments', {'trainer_member_id': trainer, 'trainee_member_id': me});

  Future<void> decide(String g, String id, bool approve) async =>
      _api.post('/gyms/$g/assignments/$id/decision', {'decision': approve ? 'approve' : 'reject'});

  Future<void> endAssignment(String g, String id) async => _api.post('/gyms/$g/assignments/$id/end', {});
  Future<bool> consent(String g) async => ((await _api.get('/gyms/$g/consent')) as Map)['granted'] == true;
  Future<void> setConsent(String g, bool on) async => _api.put('/gyms/$g/consent', {'granted': on});
  Future<List<Map<String, dynamic>>> audit(String g, {bool mine = false}) async =>
      _list(await _api.get('/gyms/$g/audit', mine ? {'mine': 'true'} : null), 'entries');
  Future<void> leave(String g) async => _api.post('/gyms/$g/leave', {});
}

final gymApiProvider = Provider<GymApi>((ref) => GymApi(ref.watch(apiProvider)));

/// The person's gyms. Refresh with `ref.invalidate(gymsProvider)` after any change.
final gymsProvider = FutureProvider.autoDispose<List<GymInfo>>((ref) => ref.watch(gymApiProvider).myGyms());

/// Plain-English text for an activity-log action.
String actionLabel(String a) => switch (a) {
  'gym.created' => 'created the gym',
  'invitation.created' => 'created an invitation',
  'invitation.revoked' => 'revoked an invitation',
  'member.joined' => 'joined',
  'member.archived' => 'left the gym',
  'role.granted' => 'was given a role',
  'role.revoked' => 'lost a role',
  'consent.granted' => 'allowed admin to see health data',
  'consent.withdrawn' => 'withdrew health-data consent',
  'assignment.auto_approved' => 'got a trainer',
  'assignment.requested' => 'requested a trainer',
  'assignment.approved' => 'trainer request approved',
  'assignment.rejected' => 'trainer request rejected',
  'assignment.ended' => 'ended a trainer link',
  'health.read' => 'viewed health data',
  _ => a,
};
