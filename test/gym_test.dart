import 'dart:convert';

import 'package:bulkup/data/gym.dart';
import 'package:bulkup/data/providers.dart';
import 'package:bulkup/features/gym/gym_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    await tester.pumpAndSettle();
  }
}

Map<String, dynamic> bodyOf(FakeServer s, String path) =>
    jsonDecode(s.requests.lastWhere((r) => r.url.path == path && r.method != 'GET').body) as Map<String, dynamic>;

void main() {
  test('a pasted link or a bare code both give the token', () {
    expect(GymApi.tokenFrom('bulkup://join?token=abc_DEF-123'), 'abc_DEF-123');
    expect(GymApi.tokenFrom('  abc_DEF-123xyzabc123456  '), 'abc_DEF-123xyzabc123456');
    expect(roleLabel('SUPPORT_STAFF:RECEPTION'), 'Reception');
    expect(roleLabel('TRAINEE'), 'Member');
  });

  Future<(ProviderContainer, FakeServer, List<String>)> pump(
    WidgetTester tester,
    FakeServer s, {
    Size size = const Size(400, 900),
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final shared = <String>[];
    final container = ProviderContainer(
      overrides: [
        apiProvider.overrideWithValue(s.api()),
        shareTextProvider.overrideWithValue((t) async => shared.add(t)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GymScreen()),
      ),
    );
    await settle(tester);
    return (container, s, shared);
  }

  testWidgets('no gym yet: join with a pasted link, answering the health-data question first', (tester) async {
    final s = FakeServer();
    var joined = false;
    s.on(
      'GET /gyms',
      (_) => {
        'gyms': joined
            ? [
                _gym(['TRAINEE']),
              ]
            : [],
      },
    );
    var tries = 0;
    s.on('POST /invitations/accept', (r) {
      tries++;
      final b = jsonDecode(r.body) as Map;
      if (b['health_consent'] == null) {
        return http.Response(
          jsonEncode({'error': 'health_consent (true or false) is required when joining as a trainee'}),
          400,
        );
      }
      joined = true;
      return {'gym_id': '9', 'member_id': '5', 'role': 'TRAINEE'};
    });
    _traineeRoutes(s);
    await pump(tester, s);
    expect(find.text('Get started'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('join-input')),
      'Join: bulkup://join?token=Tok_en-1234567890abcdefghij',
    );
    await tester.ensureVisible(find.byKey(const Key('join-btn')));
    await tester.tap(find.byKey(const Key('join-btn')));
    await settle(tester);
    expect(find.textContaining('Share your health data'), findsOneWidget);
    await tester.tap(find.byKey(const Key('consent-yes')));
    await settle(tester);

    expect(tries, 2);
    expect(bodyOf(s, '/invitations/accept'), {'token': 'Tok_en-1234567890abcdefghij', 'health_consent': true});
    expect(find.byKey(const Key('gym-title')), findsOneWidget);
    expect(find.byKey(const Key('consent-switch')), findsOneWidget);
  });

  testWidgets('a used or unknown invitation shows a plain message', (tester) async {
    final s = FakeServer();
    s.on('GET /gyms', (_) => {'gyms': []});
    s.on(
      'POST /invitations/accept',
      (_) => http.Response(jsonEncode({'error': 'invitation is used, revoked or expired'}), 410),
    );
    await pump(tester, s);
    await tester.enterText(find.byKey(const Key('join-input')), 'abcdefghijklmnopqrstuvwxyz');
    await tester.ensureVisible(find.byKey(const Key('join-btn')));
    await tester.tap(find.byKey(const Key('join-btn')));
    await settle(tester);
    expect(find.textContaining('already used, revoked or has expired'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('join-input')), 'short');
    tester.widget<FilledButton>(find.byKey(const Key('join-btn'))).onPressed!();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Paste the invitation link or code you were sent.'), findsOneWidget);
  });

  testWidgets('member: consent switch, trainer request and leaving', (tester) async {
    final s = FakeServer();
    var gone = false;
    s.on(
      'GET /gyms',
      (_) => {
        'gyms': gone
            ? []
            : [
                _gym(['TRAINEE']),
              ],
      },
    );
    _traineeRoutes(s);
    s.on('PUT /gyms/9/consent', (_) => {'granted': false});
    s.on('POST /gyms/9/assignments', (_) => http.Response(jsonEncode({'assignment': {}}), 201));
    s.on('POST /gyms/9/leave', (_) {
      gone = true;
      return {'ok': true};
    });
    await pump(tester, s);

    expect(find.text('Nobody has viewed your data.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('consent-switch')));
    await settle(tester);
    expect(bodyOf(s, '/gyms/9/consent'), {'granted': false});

    await tester.ensureVisible(find.byKey(const Key('request-trainer')));
    await tester.tap(find.byKey(const Key('request-trainer')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('trainer-31')));
    await settle(tester);
    expect(bodyOf(s, '/gyms/9/assignments'), {'trainer_member_id': '31', 'trainee_member_id': '5'});
    expect(find.text('Trainer added.'), findsOneWidget, reason: 'first trainer is approved at once');

    await tester.ensureVisible(find.byKey(const Key('leave-gym')));
    await tester.tap(find.byKey(const Key('leave-gym')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('leave-confirm')));
    await settle(tester);
    expect(s.requests.any((r) => r.method == 'POST' && r.url.path == '/gyms/9/leave'), isTrue);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('admin: create and share an invitation, approve a trainer request', (tester) async {
    final s = FakeServer();
    s.on(
      'GET /gyms',
      (_) => {
        'gyms': [
          _gym(['ADMIN']),
        ],
      },
    );
    s.on('GET /gyms/9/invitations', (_) => {'invitations': []});
    s.on(
      'GET /gyms/9/members',
      (_) => {
        'members': [
          {
            'member_id': '5',
            'name': 'Pritam',
            'status': 'active',
            'roles': ['ADMIN'],
          },
          {
            'member_id': '6',
            'name': 'Asha',
            'status': 'active',
            'roles': ['TRAINEE'],
          },
          {
            'member_id': '7',
            'name': 'Ravi',
            'status': 'active',
            'roles': ['TRAINER'],
          },
        ],
      },
    );
    var decided = false;
    s.on(
      'GET /gyms/9/assignments',
      (_) => {
        'assignments': decided
            ? []
            : [
                {'ROWID': '70', 'trainer_member_id': '7', 'trainee_member_id': '6', 'status': 'requested'},
              ],
      },
    );
    s.on('GET /gyms/9/audit', (_) => {'entries': []});
    s.on(
      'POST /gyms/9/invitations',
      (_) => http.Response(
        jsonEncode({'invitation_id': '1', 'token': 'SECRETTOKEN123', 'link': 'bulkup://join?token=SECRETTOKEN123'}),
        201,
      ),
    );
    s.on('POST /gyms/9/assignments/70/decision', (_) {
      decided = true;
      return {'assignment': {}};
    });
    final (_, _, shared) = await pump(tester, s);

    expect(find.text('Asha → Ravi'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('role-SUPPORT_STAFF')));
    await tester.tap(find.byKey(const Key('role-SUPPORT_STAFF')));
    await tester.pump();
    await tester.tap(find.text('Reception'));
    await tester.ensureVisible(find.byKey(const Key('create-invite')));
    await tester.tap(find.byKey(const Key('create-invite')));
    await settle(tester);
    expect(bodyOf(s, '/gyms/9/invitations'), {'role': 'SUPPORT_STAFF', 'sub_role': 'RECEPTION'});
    expect(find.textContaining('SECRETTOKEN123'), findsOneWidget);
    await tester.tap(find.byKey(const Key('invite-share')));
    await tester.pump();
    expect(shared.single, allOf(contains('Iron House'), contains('Reception'), contains('SECRETTOKEN123')));
    await tester.tapAt(const Offset(10, 10)); // dismiss the sheet
    await settle(tester);

    await tester.ensureVisible(find.byKey(const Key('approve-70')));
    await tester.tap(find.byKey(const Key('approve-70')));
    await settle(tester);
    expect(bodyOf(s, '/gyms/9/assignments/70/decision'), {'decision': 'approve'});
    expect(find.text('Asha → Ravi'), findsNothing);
  });

  testWidgets('a server error shows its message, and the screen fits a small phone at large text', (tester) async {
    final s = FakeServer();
    s.on(
      'GET /gyms',
      (_) => {
        'gyms': [
          _gym(['TRAINER', 'HOUSEKEEPING']),
        ],
      },
    );
    s.on('GET /gyms/9/clients', (_) => {'clients': []});
    await pump(tester, s, size: const Size(320, 640));
    expect(find.textContaining('No clients yet'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final off = FakeServer()..offline = true;
    await pump(tester, off);
    expect(find.textContaining('online'), findsWidgets);
  });

  testWidgets('trainer: sees clients and check-ins; a refusal shows the reason', (tester) async {
    final s = FakeServer();
    s.on(
      'GET /gyms',
      (_) => {
        'gyms': [
          _gym(['TRAINER']),
        ],
      },
    );
    s.on(
      'GET /gyms/9/clients',
      (_) => {
        'clients': [
          {'assignment_id': '70', 'member_id': '6', 'name': 'Asha'},
          {'assignment_id': '71', 'member_id': '8', 'name': 'Dev'},
        ],
      },
    );
    s.on(
      'GET /gyms/9/members/6/checkins',
      (_) => {
        'checkins': [
          {'week_start': '2026-12-07', 'weight_kg': '64.2', 'waist_cm': '', 'note': 'good week'},
          {'week_start': '2026-11-30', 'weight_kg': '63.5', 'waist_cm': '78', 'note': ''},
          {'week_start': '2026-11-23', 'weight_kg': '62.9', 'waist_cm': '', 'note': ''},
        ],
      },
    );
    s.on(
      'GET /gyms/9/members/8/checkins',
      (_) => http.Response(jsonEncode({'error': 'member has not shared health data'}), 403),
    );
    await pump(tester, s);
    expect(find.text('Asha'), findsOneWidget);

    await tester.tap(find.byKey(const Key('client-6')));
    await settle(tester);
    expect(find.byKey(const Key('latest-weight')), findsOneWidget);
    expect(find.text('64.2 kg'), findsWidgets);
    expect(find.text('+1.3 kg since first'), findsOneWidget);
    expect(find.textContaining('the member can see that you looked'), findsOneWidget);
    await tester.tap(find.byKey(const Key('client-back')));
    await settle(tester);

    await tester.tap(find.byKey(const Key('client-8')));
    await settle(tester);
    expect(find.text('member has not shared health data'), findsOneWidget);
  });
}

Map<String, dynamic> _gym(List<String> roles) => {
  'gym_id': '9',
  'name': 'Iron House',
  'member_id': '5',
  'roles': roles,
};

void _traineeRoutes(FakeServer s) {
  s.on('GET /gyms/9/consent', (_) => {'granted': true});
  s.on('GET /gyms/9/assignments', (_) => {'assignments': []});
  s.on(
    'GET /gyms/9/trainers',
    (_) => {
      'trainers': [
        {'member_id': '31', 'name': 'Ravi'},
      ],
    },
  );
  s.on('GET /gyms/9/audit', (_) => {'entries': []});
}
