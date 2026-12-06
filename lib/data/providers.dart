import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../core/appetite.dart';
import '../core/clock.dart';
import '../core/config.dart';
import '../core/nutrition.dart';
import '../core/progress.dart';
import '../core/reminders.dart';
import 'api.dart';
import 'auth.dart';
import 'db.dart';
import 'reminders.dart';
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
      state = SessionState(Phase.signedOut, friendlyAuthError(e).message);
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
        state = const SessionState(Phase.signedOut); // closed the page: nothing to report
        return;
      }
      await _resolveProfile();
    } catch (e) {
      final f = friendlyAuthError(e);
      state = SessionState(Phase.signedOut, f.cancelled ? null : f.message);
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

/// Emits true when the phone regains any network. Overridden in tests.
final onlineEventsProvider = Provider<Stream<bool>>(
  (ref) => Connectivity().onConnectivityChanged.map((r) => r.any((c) => c != ConnectivityResult.none)),
);

final currentEmailProvider = FutureProvider<String?>((ref) async {
  ref.watch(sessionProvider.select((s) => s.phase));
  return ref.read(authProvider).currentEmail();
});

enum SyncStatus { idle, syncing, offline, error }

/// Pushes pending entries shortly after each change, every few minutes,
/// when the network comes back, and whenever the app returns to the foreground.
class SyncController extends Notifier<SyncStatus> {
  Timer? _debounce;
  Timer? _periodic;

  @override
  SyncStatus build() {
    _periodic = Timer.periodic(const Duration(minutes: 3), (_) => syncNow());
    ref.listen(pendingCountProvider, (_, next) {
      if ((next.value ?? 0) > 0) schedule();
    });
    // Back online: push what was logged offline right away (after a short
    // pause so DNS/radio settle).
    final online = ref.read(onlineEventsProvider).listen((up) {
      if (up && state != SyncStatus.syncing) schedule(const Duration(seconds: 3));
    });
    ref.onDispose(() {
      _debounce?.cancel();
      _periodic?.cancel();
      online.cancel();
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

  /// Push, then pull recent workouts from the server.
  Future<void> refreshWorkouts() async {
    await syncNow();
    if (state == SyncStatus.offline) return;
    try {
      await ref.read(repoProvider).pullWorkouts();
    } on ApiException catch (e) {
      if (e.isOffline) state = SyncStatus.offline;
    }
  }

  Future<void> refreshCheckins() async {
    await syncNow();
    if (state == SyncStatus.offline) return;
    try {
      await ref.read(repoProvider).pullCheckins();
    } on ApiException catch (e) {
      if (e.isOffline) state = SyncStatus.offline;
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

// ---------------- workouts ----------------

final activeSessionProvider = StreamProvider<WorkoutSession?>((ref) => ref.watch(repoProvider).watchActiveSession());

final sessionSetsProvider = StreamProvider.family(
  (ref, String sessionClientId) => ref.watch(repoProvider).watchSets(sessionClientId),
);

final historyProvider = StreamProvider<List<SessionSummary>>((ref) => ref.watch(repoProvider).watchHistory());

final checkinsProvider = StreamProvider<List<Checkin>>((ref) => ref.watch(repoProvider).watchCheckins());

final exercisesProvider = FutureProvider<List<Exercise>>((ref) => ref.watch(repoProvider).exercises());

/// Last 7 days (IST, today included): average intake on logged days and workouts done.
final weekSummaryProvider = StreamProvider<WeekSummary>((ref) {
  final db = ref.watch(dbProvider);
  final to = Ist.date(Ist.now());
  final from = Ist.date(Ist.now().subtract(const Duration(days: 6)));
  final days = db.watchDayTotals(from, to);
  final workouts = db.watchWorkoutCount(from, to);
  return days.asyncExpand((d) => workouts.map((w) => WeekSummary.from(d, w)));
});

final strengthProvider = StreamProvider<List<Strength>>(
  (ref) => ref.watch(dbProvider).watchWorkSets().map(strengthByExercise),
);

/// The earlier day "Same as last time" would copy for a slot (null = nothing to copy).
final repeatSourceProvider = StreamProvider.autoDispose.family<String?, (String, String)>(
  (ref, key) => ref.watch(dbProvider).watchRepeatSource(key.$1, key.$2),
);

// ---------------- meal reminders ----------------

final reminderNotifierProvider = Provider<ReminderNotifier>((ref) => LocalNotifier());

/// The user's on/off choice, kept on the phone (off until they switch it on).
class RemindersEnabled extends Notifier<bool> {
  @override
  bool build() {
    ref.read(dbProvider).readJson('reminders').then((j) {
      if (ref.mounted && j?['on'] == true) state = true;
    });
    return false;
  }

  /// Returns false if the user declined the notification permission.
  Future<bool> set(bool on) async {
    if (on && !await ref.read(reminderNotifierProvider).requestPermission()) return false;
    await ref.read(dbProvider).writeJson('reminders', {'on': on});
    state = on;
    return true;
  }
}

final remindersEnabledProvider = NotifierProvider<RemindersEnabled, bool>(RemindersEnabled.new);

final _loggedSlotKeysProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(dbProvider).watchLoggedSlotKeys(Ist.date(Ist.now().subtract(const Duration(days: 1)))),
);

/// Keeps the phone's scheduled nudges in step with the slots, what is logged and the on/off switch.
/// Invalidate it (app resume) to re-plan from the current time.
final reminderSchedulerProvider = Provider<void>((ref) {
  final on = ref.watch(remindersEnabledProvider);
  final slots = ref.watch(slotsProvider).value ?? const <Slot>[];
  final logged = ref.watch(_loggedSlotKeysProvider).value ?? const <String>{};
  final plan = on
      ? planReminders(
          slots: [for (final s in slots) (id: s.id, name: s.name, timeHhmm: s.timeHhmm)],
          logged: logged,
          nowIst: Ist.now(),
        )
      : const <Reminder>[];
  ref.read(reminderNotifierProvider).replaceAll(plan).catchError((_) {});
});

final templatesProvider = StreamProvider<List<MealTemplate>>((ref) => ref.watch(repoProvider).watchTemplates());

// ---------------- appetite engine ----------------

/// Foods the engine may suggest, from the phone's own copy.
final suggestionFoodsProvider = StreamProvider<List<Food>>((ref) => ref.watch(dbProvider).watchSuggestionFoods());

/// What the person usually eats in one go, from the last 14 days.
final comfortableMealProvider = StreamProvider<double>(
  (ref) =>
      ref.watch(dbProvider).watchMealKcal(Ist.date(Ist.now().subtract(const Duration(days: 14)))).map(comfortableMeal),
);

const hungerValidFor = Duration(hours: 3);

/// The last 1–5 hunger answer, kept for three hours (null = not asked / expired).
class HungerLevel extends Notifier<int?> {
  @override
  int? build() {
    ref.read(dbProvider).readJson('hunger').then((j) {
      if (!ref.mounted || j == null) return;
      final at = DateTime.tryParse('${j['at']}');
      final level = j['level'];
      if (at != null && level is int && Ist.now().difference(at) < hungerValidFor) state = level;
    });
    return null;
  }

  Future<void> set(int? level) async {
    state = level;
    if (level != null) {
      await ref.read(dbProvider).writeJson('hunger', {'at': Ist.now().toIso8601String(), 'level': level});
    }
  }
}

final hungerProvider = NotifierProvider<HungerLevel, int?>(HungerLevel.new);

// ---------------- cook share ----------------

/// Opens the phone's share sheet (WhatsApp is one of the targets). Overridden in tests.
final shareTextProvider = Provider<Future<void> Function(String)>(
  (ref) => (text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  },
);
