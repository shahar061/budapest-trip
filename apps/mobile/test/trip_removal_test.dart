import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/live_sync.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/trip_actions.dart';
import 'package:trips/src/notifications/countdown_service.dart';
import 'package:trips/src/router.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/trips/trip_removal.dart';

import 'helpers.dart';

final _db = SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false));

class _FakeActions extends TripActions {
  _FakeActions() : super(_db);

  final calls = <String>[];

  @override
  Future<void> deleteTrip(String tripId) async => calls.add('delete $tripId');

  @override
  Future<void> restoreTrip(String tripId) async => calls.add('restore $tripId');

  @override
  Future<void> leaveTrip(String tripId) async => calls.add('leave $tripId');
}

/// Reminders are not scheduled in tests.
class _NoSync extends CountdownSync {
  _NoSync(super.ref);

  @override
  void soon() {}
}

final _mine = Trip(id: 't1', name: 'בודפשט', startDate: DateTime(2027, 3, 13), endDate: DateTime(2027, 3, 17), createdBy: 'me');

Widget _app(GoRouter router, {required Trip trip, required _FakeActions actions, List<DeletedTrip> deleted = const []}) =>
    ProviderScope(
      overrides: [
        supabaseProvider.overrideWithValue(_db),
        currentUserIdProvider.overrideWithValue('me'),
        tripsProvider.overrideWith((ref) async => const []),
        deletedTripsProvider.overrideWith((ref) async => deleted),
        tripDataProvider.overrideWith((ref, id) async => TripData(trip: trip, places: places, items: items)),
        tripLiveProvider.overrideWith((ref, id) {}),
        tripActionsProvider.overrideWithValue(actions),
        countdownSyncProvider.overrideWith(_NoSync.new),
      ],
      child: MaterialApp.router(
        theme: buildTheme(),
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    );

void main() {
  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> scrollToRow(WidgetTester tester, String label) async {
    await tester.scrollUntilVisible(find.text(label), 200, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
  }

  testWidgets('the creator deletes the trip after confirming, lands on the trips list and can undo', (tester) async {
    await phone(tester);
    final actions = _FakeActions();
    final router = buildRouter(signedIn: () => true, initialLocation: '/t/t1/more');
    await tester.pumpWidget(_app(router, trip: _mine, actions: actions));
    await tester.pumpAndSettle();

    expect(find.text('עזיבת הטיול'), findsNothing);
    await scrollToRow(tester, 'מחיקת הטיול');
    await tester.tap(find.text('מחיקת הטיול'));
    await tester.pumpAndSettle();
    expect(find.text('למחוק את בודפשט?'), findsOneWidget);

    // Cancel does nothing.
    await tester.tap(find.text('ביטול'));
    await tester.pumpAndSettle();
    expect(actions.calls, isEmpty);
    expect(find.text('למחוק את בודפשט?'), findsNothing);

    await tester.tap(find.text('מחיקת הטיול'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'מחיקת הטיול'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['delete t1']);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    expect(find.text('הטיול ״בודפשט״ נמחק'), findsOneWidget);

    await tester.tap(find.widgetWithText(SnackBarAction, 'ביטול'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['delete t1', 'restore t1']);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/t/t1/today');
  });

  testWidgets('a companion leaves the trip instead of deleting it', (tester) async {
    await phone(tester);
    final actions = _FakeActions();
    final router = buildRouter(signedIn: () => true, initialLocation: '/t/t1/more');
    final theirs = Trip(id: 't1', name: 'בודפשט', startDate: DateTime(2027, 3, 13), endDate: DateTime(2027, 3, 17), createdBy: 'someone');
    await tester.pumpWidget(_app(router, trip: theirs, actions: actions));
    await tester.pumpAndSettle();

    expect(find.text('מחיקת הטיול'), findsNothing);
    await scrollToRow(tester, 'עזיבת הטיול');
    await tester.tap(find.text('עזיבת הטיול'));
    await tester.pumpAndSettle();
    expect(find.text('לעזוב את בודפשט?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'עזיבת הטיול'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['leave t1']);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    expect(find.text('עזבת את ״בודפשט״'), findsOneWidget);
  });

  testWidgets('recently deleted lists the trips with days left and restores one', (tester) async {
    await phone(tester);
    final actions = _FakeActions();
    final now = DateTime.now();
    final deleted = [
      DeletedTrip(trip: _mine, deletedAt: now.subtract(const Duration(hours: 1)), purgeAt: now.add(const Duration(days: 30))),
      DeletedTrip(
        trip: Trip(id: 't0', name: 'רומא', startDate: DateTime(2026, 5, 4), endDate: DateTime(2026, 5, 9), createdBy: 'me'),
        deletedAt: now.subtract(const Duration(days: 26, hours: 1)),
        purgeAt: now.add(const Duration(days: 3, hours: 23)),
      ),
    ];
    final router = buildRouter(signedIn: () => true, initialLocation: '/');
    await tester.pumpWidget(_app(router, trip: _mine, actions: actions, deleted: deleted));
    await tester.pumpAndSettle();

    await tester.tap(find.text('נמחקו לאחרונה (2)'));
    await tester.pumpAndSettle();
    expect(find.byType(TrashScreen), findsOneWidget);
    expect(find.text('נמחק היום · נשארו 30 ימים'), findsOneWidget);
    expect(find.text('נמחק לפני 26 ימים · נשארו 4 ימים'), findsOneWidget);

    await tester.tap(find.text('שחזור').first);
    await tester.pumpAndSettle();
    expect(actions.calls, ['restore t1']);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/t/t1/today');
  });
}
