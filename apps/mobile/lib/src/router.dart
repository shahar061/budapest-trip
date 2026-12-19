import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/sign_in_screen.dart';
import 'data/providers.dart';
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

  return GoRouter(
    refreshListenable: changes,
    redirect: (context, state) {
      final signedIn = auth.currentSession != null;
      final atSignIn = state.matchedLocation == '/sign-in';
      if (!signedIn) return atSignIn ? null : '/sign-in';
      if (atSignIn) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/sign-in', builder: (context, state) => const SignInScreen()),
      GoRoute(path: '/', builder: (context, state) => const TripsScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => TripShell(tripId: state.pathParameters['tripId']!, shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/t/:tripId', builder: (context, state) => TodayScreen(tripId: state.pathParameters['tripId']!)),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/t/:tripId/pool', builder: (context, state) => PoolScreen(tripId: state.pathParameters['tripId']!)),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/t/:tripId/map', builder: (context, state) => const ComingSoon(title: 'מפה', note: 'מפת היום עם המסלול בין העצירות')),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/t/:tripId/more', builder: (context, state) => MoreScreen(tripId: state.pathParameters['tripId']!)),
          ]),
        ],
      ),
    ],
  );
});
