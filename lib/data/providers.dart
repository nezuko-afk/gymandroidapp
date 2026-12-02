import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/config.dart';
import '../core/nutrition.dart';
import 'api.dart';
import 'auth.dart';
import 'db.dart';
import 'repository.dart';

// Overridden in tests.
final authProvider = Provider<AuthService>((ref) => CatalystAuthService());
final dbProvider = Provider<AppDb>((ref) {
  final db = AppDb();
  ref.onDispose(db.close);
  return db;
});

final apiProvider = Provider<Api>((ref) {
  final auth = ref.watch(authProvider);
  return Api(baseUrl: AppConfig.apiBase, token: auth.accessToken);
});

final repoProvider = Provider<Repository>((ref) => Repository(ref.watch(dbProvider), ref.watch(apiProvider)));

// ---------------- session ----------------

enum Phase { loading, signedOut, needsOnboarding, ready }

class SessionState {
  final Phase phase;
  final String? error;
  const SessionState(this.phase, [this.error]);
}

/// Decides which part of the app to show. Works offline once a profile
/// has been cached on the phone.
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    Future.microtask(bootstrap);
    return const SessionState(Phase.loading);
  }

  AuthService get _auth => ref.read(authProvider);
  Repository get _repo => ref.read(repoProvider);

  Future<void> bootstrap() async {
    try {
      if (!await _auth.isSignedIn()) {
        state = const SessionState(Phase.signedOut);
        return;
      }
      await _resolveProfile();
    } catch (e) {
      state = SessionState(Phase.signedOut, '$e');
    }
  }

  Future<void> _resolveProfile() async {
    if (await _repo.hasLocalProfile()) {
      state = const SessionState(Phase.ready);
      unawaited(_repo.refreshMe().then((_) {}, onError: (_) {})); // refresh quietly
      return;
    }
    try {
      final has = await _repo.refreshMe();
      state = SessionState(has ? Phase.ready : Phase.needsOnboarding);
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        state = const SessionState(Phase.signedOut, 'Your session expired. Please sign in again.');
      } else {
        // Offline on a fresh install: can't know yet, so ask to onboard;
        // POST /onboarding will tell us (409) if a profile already exists.
        state = SessionState(Phase.needsOnboarding, e.message);
      }
    }
  }

  Future<void> signIn() async {
    state = const SessionState(Phase.loading);
    try {
      await _auth.signIn();
      if (!await _auth.isSignedIn()) {
        state = const SessionState(Phase.signedOut, 'Sign-in was cancelled.');
        return;
      }
      await _resolveProfile();
    } catch (e) {
      state = SessionState(Phase.signedOut, 'Sign-in failed: $e');
    }
  }

  void onboarded() => state = const SessionState(Phase.ready);

  /// Called when onboarding hits 409: a profile exists, fetch it.
  Future<void> adoptExistingProfile() => _resolveProfile();

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } finally {
      await _repo.clearLocal();
      state = const SessionState(Phase.signedOut);
    }
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);

// ---------------- data streams ----------------

final meProvider = StreamProvider<Map<String, dynamic>?>((ref) => ref.watch(repoProvider).watchMe());

final targetsProvider = Provider<Targets?>((ref) {
  final t = ref.watch(meProvider).value?['targets'];
  return t is Map<String, dynamic> ? Targets.fromJson(t) : null;
});

final slotsProvider = StreamProvider((ref) => ref.watch(repoProvider).watchSlots());

final selectedDateProvider = NotifierProvider<SelectedDate, String>(SelectedDate.new);

class SelectedDate extends Notifier<String> {
  @override
  String build() => Ist.today();
  void select(String d) => state = d;
}

final dayLogsProvider = StreamProvider.family((ref, String date) => ref.watch(repoProvider).watchDay(date));

final pendingCountProvider = StreamProvider<int>((ref) => ref.watch(repoProvider).watchPending());

final loggedDatesProvider = StreamProvider.family(
  (ref, (String, String) range) => ref.watch(dbProvider).watchLoggedDates(range.$1, range.$2),
);

// ---------------- sync ----------------

enum SyncStatus { idle, syncing, offline, error }

/// Pushes pending entries shortly after each change, every few minutes,
/// and whenever the app comes back to the foreground.
class SyncController extends Notifier<SyncStatus> {
  Timer? _debounce;
  Timer? _periodic;

  @override
  SyncStatus build() {
    _periodic = Timer.periodic(const Duration(minutes: 3), (_) => syncNow());
    ref.listen(pendingCountProvider, (_, next) {
      if ((next.value ?? 0) > 0) schedule();
    });
    ref.onDispose(() {
      _debounce?.cancel();
      _periodic?.cancel();
    });
    return SyncStatus.idle;
  }

  void schedule([Duration delay = const Duration(seconds: 2)]) {
    _debounce?.cancel();
    _debounce = Timer(delay, syncNow);
  }

  Future<SyncResult?> syncNow() async {
    if (ref.read(sessionProvider).phase != Phase.ready) return null;
    state = SyncStatus.syncing;
    try {
      final r = await ref.read(repoProvider).sync();
      state = SyncStatus.idle;
      return r;
    } on ApiException catch (e) {
      state = e.isOffline ? SyncStatus.offline : SyncStatus.error;
      if (e.isUnauthorized) unawaited(ref.read(sessionProvider.notifier).bootstrap());
      return null;
    } catch (_) {
      state = SyncStatus.error;
      return null;
    }
  }

  /// Push, then pull the given day from the server.
  Future<void> refreshDay(String date) async {
    await syncNow();
    if (state == SyncStatus.offline) return;
    try {
      await ref.read(repoProvider).pullDay(date);
    } on ApiException catch (e) {
      if (e.isOffline) state = SyncStatus.offline;
    }
  }
}

final syncProvider = NotifierProvider<SyncController, SyncStatus>(SyncController.new);
