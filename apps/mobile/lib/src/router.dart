import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/sign_in_screen.dart';
import 'data/providers.dart';
import 'imports/imports_screen.dart';
import 'map/map_screen.dart';
import 'pool/pool_screen.dart';
import 'shell/more_screen.dart';
import 'shell/trip_shell.dart';
import 'today/today_screen.dart';
import 'trips/trips_screen.dart';

/// Re-runs the router's redirect whenever Supabase signs the user in or out.
class _AuthChanges extends ChangeNotifier {
  _AuthChanges(GoTrueClient auth) {
    _sub = auth.onAuthStateChange.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(supabaseProvider).auth;
  final changes = _AuthChanges(auth);
  ref.onDispose(changes.dispose);
  return buildRouter(signedIn: () => auth.currentSession != null, refresh: changes);
});

/// The app's routes. A trip's tabs live under `/t/:tripId` as `today`, `pool`, `map` and `more`,
/// because go_router can't use a parameterized route as a tab's first location; the shell fills
/// `tripId` in from the current trip when switching tabs. Imports open over the tabs.
GoRouter buildRouter({required bool Function() signedIn, Listenable? refresh, String initialLocation = '/'}) {
  String trip(GoRouterState state) => state.pathParameters['tripId']!;

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refresh,
    redirect: (context, state) {
      final atSignIn = state.matchedLocation == '/sign-in';
      if (!signedIn()) return atSignIn ? null : '/sign-in';
      if (atSignIn) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/sign-in', builder: (context, state) => const SignInScreen()),
      GoRoute(path: '/', builder: (context, state) => const TripsScreen()),
      GoRoute(
        path: '/t/:tripId',
        // The trip itself opens on its לו״ז tab.
        redirect: (context, state) => state.uri.path == '/t/${trip(state)}' ? '/t/${trip(state)}/today' : null,
        routes: [
          // Full-screen pages over the tabs.
          GoRoute(
            path: 'imports',
            builder: (context, state) => ImportsScreen(tripId: trip(state)),
            routes: [
              GoRoute(
                path: ':importId',
                builder: (context, state) => ImportScreen(tripId: trip(state), importId: state.pathParameters['importId']!),
              ),
            ],
          ),
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) => TripShell(tripId: trip(state), shell: shell),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'today',
                    builder: (context, state) => TodayScreen(tripId: trip(state)),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'pool',
                    builder: (context, state) => PoolScreen(tripId: trip(state)),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'map',
                    builder: (context, state) => MapScreen(tripId: trip(state)),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'more',
                    builder: (context, state) => MoreScreen(tripId: trip(state)),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
