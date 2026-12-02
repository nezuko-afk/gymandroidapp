import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'data/providers.dart';
import 'features/auth/sign_in_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/shell/shell.dart';
import 'features/today/today_screen.dart';

/// Re-runs router redirects whenever the session phase changes.
class _SessionListenable extends ChangeNotifier {
  _SessionListenable(Ref ref) {
    ref.listen(sessionProvider, (_, _) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _SessionListenable(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/today',
    refreshListenable: refresh,
    redirect: (context, state) {
      final phase = ref.read(sessionProvider).phase;
      final loc = state.matchedLocation;
      final target = switch (phase) {
        Phase.loading => '/splash',
        Phase.signedOut => '/sign-in',
        Phase.needsOnboarding => '/onboarding',
        Phase.ready => null,
      };
      if (target != null) return loc == target ? null : target;
      return const {'/splash', '/sign-in', '/onboarding'}.contains(loc) ? '/today' : null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const _Splash()),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/today', builder: (_, _) => const TodayScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/train',
                builder: (_, _) => const ComingSoon(
                  title: 'Train',
                  blurb: 'Log sets fast between rest periods — even with no signal in the gym basement.',
                  points: [
                    'Start a session and log sets in two taps',
                    '69 exercises with your last weight pre-filled',
                    'Warm-up sets kept out of your volume',
                  ],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                builder: (_, _) => const ComingSoon(
                  title: 'Progress',
                  blurb: 'A Monday weigh-in that adjusts your calories for you.',
                  points: [
                    'Weekly weight, waist and a forearm photo',
                    'Calories nudged up if you gain under 0.1 kg/week',
                    'Trend line, not daily noise',
                  ],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())],
          ),
        ],
      ),
    ],
  );
});

class BulkUpApp extends ConsumerWidget {
  const BulkUpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(syncProvider); // keep background sync alive
    return MaterialApp.router(
      title: 'BulkUp',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        // Honour the phone's font-size setting, capped so screens stay
        // usable (Android allows up to 2x).
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: mq.textScaler.clamp(minScaleFactor: 0.85, maxScaleFactor: 1.35)),
          child: _Lifecycle(child: child!),
        );
      },
    );
  }
}

/// Syncs when the app returns to the foreground.
class _Lifecycle extends ConsumerStatefulWidget {
  const _Lifecycle({required this.child});
  final Widget child;

  @override
  ConsumerState<_Lifecycle> createState() => _LifecycleState();
}

class _LifecycleState extends ConsumerState<_Lifecycle> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) ref.read(syncProvider.notifier).schedule(Duration.zero);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Text(
        'BulkUp',
        style: TextStyle(color: BColors.lime, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 1),
      ),
    ),
  );
}
