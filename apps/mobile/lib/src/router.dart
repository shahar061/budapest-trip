import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'account/delete_account_screen.dart';
import 'auth/sign_in_screen.dart';
import 'checklist/checklist_screen.dart';
import 'data/providers.dart';
import 'documents/documents_screen.dart';
import 'expenses/expenses_screen.dart';
import 'home/home_screen.dart';
import 'imports/imports_screen.dart';
import 'map/map_screen.dart';
import 'notifications/countdown.dart';
import 'notifications/countdown_service.dart';
import 'notifications/notifications_screen.dart';
import 'pool/pool_screen.dart';
import 'safety/blocked_screen.dart';
import 'settings/settings_screen.dart';
import 'share/share_intake.dart';
import 'share/share_screen.dart';
import 'shell/more_screen.dart';
import 'shell/trip_shell.dart';
import 'stays/stays_screen.dart';
import 'timeline/timeline_screen.dart';
import 'today/today_screen.dart';
import 'travelers/travelers_screen.dart';
import 'trips/new_trip_screen.dart';
import 'trips/trip_removal.dart';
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

/// Opens the screen a countdown reminder points to, over the trip's הטיול tab.
void openCountdownTap(GoRouter router, CountdownTap tap) {
  final base = '/t/${tap.tripId}';
  router.go('$base/home');
  final page = tap.action == 'mute'
      ? 'notifications'
      : switch (tap.target) {
          CountdownTarget.checklist => 'checklist',
          CountdownTarget.packing => 'checklist?tab=pack',
          CountdownTarget.stays => 'stays',
          CountdownTarget.documents => 'documents',
          CountdownTarget.today => null,
        };
  if (page != null) router.push('$base/$page');
}

/// The app's routes. A trip's tabs live under `/t/:tripId` as `home`, `today`, `pool`, `map` and `more`,
/// because go_router can't use a parameterized route as a tab's first location; the shell fills
/// `tripId` in from the current trip when switching tabs. The checklist, imports, expenses, documents, stays, the timeline and reminder settings open over the tabs; `/share` takes links shared from other apps.
GoRouter buildRouter({required bool Function() signedIn, Listenable? refresh, String initialLocation = '/'}) {
  String trip(GoRouterState state) => state.pathParameters['tripId']!;

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refresh,
    redirect: (context, state) {
      final atSignIn = state.matchedLocation == '/sign-in';
      if (!signedIn()) return atSignIn ? null : '/sign-in';
      // A link shared before signing in waits for the sign-in.
      if (atSignIn) return shareInbox.value != null ? '/share' : '/';
      return null;
    },
    routes: [
      GoRoute(path: '/sign-in', builder: (context, state) => const SignInScreen()),
      GoRoute(path: '/', builder: (context, state) => const TripsScreen()),
      // The new-trip wizard slides up over the trips list or the trip it was opened from.
      GoRoute(path: '/new', pageBuilder: (context, state) => const MaterialPage(fullscreenDialog: true, child: NewTripScreen())),
      GoRoute(path: '/share', builder: (context, state) => const ShareScreen()),
      GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
      GoRoute(path: '/settings/delete-account', builder: (context, state) => const DeleteAccountScreen()),
      GoRoute(path: '/settings/blocked', builder: (context, state) => const BlockedScreen()),
      GoRoute(path: '/trash', builder: (context, state) => const TrashScreen()),
      GoRoute(
        path: '/t/:tripId',
        // The trip itself opens on its הטיול tab.
        redirect: (context, state) => state.uri.path == '/t/${trip(state)}' ? '/t/${trip(state)}/home' : null,
        routes: [
          // Full-screen pages over the tabs.
          GoRoute(path: 'expenses', builder: (context, state) => ExpensesScreen(tripId: trip(state), openAdd: state.uri.queryParameters['add'] == '1')),
          GoRoute(
            path: 'checklist',
            builder: (context, state) => ChecklistScreen(tripId: trip(state), startOnPacking: state.uri.queryParameters['tab'] == 'pack'),
          ),
          GoRoute(path: 'stays', builder: (context, state) => StaysScreen(tripId: trip(state))),
          GoRoute(path: 'travelers', builder: (context, state) => TravelersScreen(tripId: trip(state))),
          GoRoute(path: 'timeline', builder: (context, state) => TimelineScreen(tripId: trip(state))),
          GoRoute(path: 'notifications', builder: (context, state) => NotificationsScreen(tripId: trip(state))),
          GoRoute(path: 'documents', builder: (context, state) => DocumentsScreen(tripId: trip(state), openAdd: state.uri.queryParameters['add'] == '1')),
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
                    path: 'home',
                    builder: (context, state) => HomeScreen(tripId: trip(state)),
                  ),
                ],
              ),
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
