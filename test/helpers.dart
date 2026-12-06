import 'dart:convert';

import 'package:bulkup/core/reminders.dart';
import 'package:bulkup/data/api.dart';
import 'package:bulkup/data/auth.dart';
import 'package:bulkup/data/db.dart';
import 'package:bulkup/data/reminders.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

AppDb memoryDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDb(NativeDatabase.memory());
}

class FakeAuth implements AuthService {
  FakeAuth({this.signedIn = true});
  bool signedIn;
  @override
  Future<void> init() async {}
  @override
  Future<bool> isSignedIn() async => signedIn;
  @override
  Future<void> signIn() async => signedIn = true;
  @override
  Future<void> signOut() async => signedIn = false;
  @override
  Future<String?> accessToken() async => signedIn ? 'test-token' : null;

  final signUps = <String>[];
  Object? signUpError;
  @override
  Future<void> signUp({required String firstName, required String email, String? lastName}) async {
    if (signUpError != null) throw signUpError!;
    signUps.add(email);
  }

  String? email = 'pritam@example.com';
  @override
  Future<String?> currentEmail() async => signedIn ? email : null;
}

/// A scriptable stand-in for bulkup_api. Records every request.
class FakeServer {
  final requests = <http.Request>[];
  bool offline = false;
  final routes = <String, Object? Function(http.Request)>{}; // may return a Future

  void on(String methodAndPath, Object? Function(http.Request) handler) => routes[methodAndPath] = handler;

  Api api() => Api(
    baseUrl: 'https://api.test',
    token: () async => 'test-token',
    client: MockClient((req) async {
      requests.add(req);
      if (offline) throw http.ClientException('offline');
      final h = routes['${req.method} ${req.url.path}'];
      if (h == null) return http.Response(jsonEncode({'error': 'not found'}), 404);
      var out = h(req);
      if (out is Future) out = await out;
      if (out is http.Response) return out;
      return http.Response(jsonEncode(out), 200, headers: {'content-type': 'application/json'});
    }),
  );

  Map<String, dynamic> lastBody(String path) =>
      jsonDecode(requests.lastWhere((r) => r.url.path == path).body) as Map<String, dynamic>;
}

/// Catalyst-style row: numbers as strings, as the real API returns them.
Map<String, dynamic> foodJson({String id = '101', String name = 'Toor dal (cooked)'}) => {
  'ROWID': id,
  'name': name,
  'name_local': 'Arhar dal',
  'category': 'dal',
  'kcal_100g': '116.00',
  'protein_100g': '6.80',
  'carbs_100g': '18.00',
  'fat_100g': '1.20',
  'is_dense': 'false',
  'is_liquid': 'false',
  'units': [
    {'unit': 'katori', 'grams': '150.00'},
  ],
};

Map<String, dynamic> mePayload() => {
  'profile': {
    'name': 'Pritam Patil',
    'sex': 'male',
    'height_cm': '180',
    'goal': 'lean_bulk',
    'activity_level': 'moderate',
  },
  'targets': {'kcal': '2730', 'protein_g': '128', 'carbs_g': '384', 'fat_g': '76'},
  'meal_slots': [
    {'ROWID': '1', 'name': 'Breakfast', 'time_hhmm': '08:00', 'sort_order': '1'},
    {'ROWID': '2', 'name': 'Lunch', 'time_hhmm': '13:30', 'sort_order': '2'},
    {'ROWID': '3', 'name': 'Dinner', 'time_hhmm': '21:30', 'sort_order': '3'},
  ],
  'latest_weight_kg': '64.00',
};

/// Records what would be scheduled; no platform plugin involved.
class FakeNotifier implements ReminderNotifier {
  bool grant = true;
  int permissionAsks = 0;
  List<Reminder> scheduled = const [];
  @override
  Future<bool> requestPermission() async {
    permissionAsks++;
    return grant;
  }

  @override
  Future<void> replaceAll(List<Reminder> reminders) async => scheduled = reminders;
}
