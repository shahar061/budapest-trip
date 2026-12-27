import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/checklist/checklist_screen.dart';
import 'package:trips/src/data/checklist.dart';
import 'package:trips/src/data/cover.dart';
import 'package:trips/src/data/documents.dart';
import 'package:trips/src/data/expenses.dart';
import 'package:trips/src/data/live_sync.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/offline_cache.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/stays.dart';
import 'package:trips/src/data/trip_actions.dart';
import 'package:trips/src/expenses/expenses_screen.dart';
import 'package:trips/src/notifications/countdown_service.dart';
import 'package:trips/src/router.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/travelers/travelers_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

final _db = SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false));

/// Travelers and invites kept in memory, changed as the database would.
class _Trip extends TripActions {
  _Trip() : super(_db);

  List<Member> members = [
    Member(userId: 'sh', displayName: 'שחר', email: 'shahar@example.com', organizer: true, joinedAt: DateTime(2026, 12, 19)),
    Member(userId: 'mi', accountName: 'מיכל לוי', email: 'michal@example.com', joinedAt: DateTime(2026, 12, 19)),
    Member(userId: 'no', displayName: 'נועה', email: 'noa@example.com', joinedAt: DateTime(2026, 12, 20)),
  ];
  List<String> invites = ['dana@example.com'];
  Set<String> declined = {};
  bool restoreInvites = false; // Someone who left by themselves gets an invitation instead.
  final calls = <String>[];
  Object? fail;

  void _edit(String id, {String? name, bool? organizer, bool? removed}) => members = [
    for (final m in members)
      m.userId != id
          ? m
          : Member(
              userId: id,
              displayName: name ?? m.displayName,
              accountName: m.accountName,
              email: m.email,
              organizer: organizer ?? m.organizer,
              joinedAt: m.joinedAt,
              removedAt: removed == null ? m.removedAt : (removed ? DateTime(2026, 12, 22) : null),
            ),
  ];

  @override
  Future<void> invite(String tripId, String email) async {
    calls.add('invite $email');
    if (fail != null) throw fail!;
    invites = [...invites, email];
  }

  @override
  Future<void> cancelInvite(String tripId, String email) async {
    calls.add('cancel $email');
    invites = [...invites.where((e) => e != email)];
  }

  @override
  Future<void> removeTraveler(String tripId, String userId) async {
    calls.add('remove $userId');
    if (fail != null) throw fail!;
    _edit(userId, removed: true);
  }

  @override
  Future<void> restoreTraveler(String tripId, String userId) async {
    calls.add('restore $userId');
    if (restoreInvites) {
      invites = [...invites, members.firstWhere((m) => m.userId == userId).email!];
      return;
    }
    _edit(userId, removed: false);
  }

  @override
  Future<void> renameTraveler(String tripId, String userId, String name) async {
    calls.add('rename $userId $name');
    if (fail != null) throw fail!;
    _edit(userId, name: name);
  }

  @override
  Future<void> transferTrip(String tripId, String userId) async {
    calls.add('transfer $userId');
    for (final m in members) {
      _edit(m.userId, organizer: m.userId == userId);
    }
  }
}

class _NoSync extends CountdownSync {
  _NoSync(super.ref);

  @override
  void soon() {}
}

Expense _expense(String id, double amount, String by) => Expense(
  id: id,
  amount: amount,
  currency: 'ILS',
  rateToHome: 1,
  category: ExpenseCategory.food,
  paidBy: by,
  spentOn: DateTime(2027, 3, 14),
  isShared: true,
  createdAt: DateTime(2027, 3, 14),
);

final _checklist = Checklist(
  items: const [
    ChecklistItem(id: 'c1', kind: ChecklistKind.task, section: ChecklistSection.money, title: 'להחליף כסף', assignee: 'no'),
    ChecklistItem(id: 'c2', kind: ChecklistKind.task, section: ChecklistSection.home, title: 'עציצים', assignee: 'no'),
  ],
  checks: const [],
);

void main() {
  late _Trip fake;
  late SharedPreferences prefs;
  Object? tripError;

  setUpAll(() async {
    final loader = FontLoader('Rubik');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      loader.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
    }
    await loader.load();
    await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  setUp(() async {
    fake = _Trip();
    tripError = null;
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Future<GoRouter> open(
    WidgetTester tester, {
    String me = 'sh',
    String at = '/t/t1/travelers',
    Locale locale = const Locale('he'),
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final router = buildRouter(signedIn: () => true, initialLocation: at);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseProvider.overrideWithValue(_db),
          prefsProvider.overrideWithValue(prefs),
          currentUserIdProvider.overrideWithValue(me),
          meProvider.overrideWithValue(me),
          tripsProvider.overrideWith((ref) async => const []),
          deletedTripsProvider.overrideWith((ref) async => const []),
          tripDataProvider.overrideWith((ref, id) async {
            if (tripError != null) throw tripError!;
            return TripData(
              trip: Trip(id: 't1', name: 'בודפשט', startDate: DateTime(2027, 3, 13), endDate: DateTime(2027, 3, 17), createdBy: 'sh', homeCurrency: 'ILS'),
              places: places,
              items: items,
            );
          }),
          tripLiveProvider.overrideWith((ref, id) {}),
          membersProvider.overrideWith((ref, id) async => fake.members),
          tripInvitesProvider.overrideWith((ref, id) async => [for (final e in fake.invites) TripInvite(email: e, declined: fake.declined.contains(e))]),
          expensesProvider.overrideWith((ref, id) async => [_expense('e1', 640, 'no'), _expense('e2', 200, 'sh')]),
          checklistProvider.overrideWith((ref, id) async => _checklist),
          staysProvider.overrideWith((ref, id) async => const []),
          documentsProvider.overrideWith((ref, id) async => const []),
          coverPhotoProvider.overrideWith((ref, id) async => null),
          tripActionsProvider.overrideWithValue(fake),
          countdownSyncProvider.overrideWith(_NoSync.new),
        ],
        child: MaterialApp.router(
          theme: buildTheme(),
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  testWidgets('lists travelers and invites', (tester) async {
    await open(tester);
    expect(find.text('בטיול (3)'), findsOneWidget);
    expect(find.text('שחר (אני)'), findsOneWidget);
    expect(find.text('מיכל לוי'), findsOneWidget); // The account's name, with none set for the trip.
    expect(find.text('dana@example.com'), findsOneWidget);
    expect(find.text('עזיבת הטיול'), findsNothing);
    await expectLater(find.byType(TravelersScreen), matchesGoldenFile('goldens/travelers.png'));

    await tap(tester, find.text('ביטול'));
    expect(fake.calls, ['cancel dana@example.com']);
    expect(find.text('dana@example.com'), findsNothing);
  });

  testWidgets('the organizer removes a traveler, undoes it, and brings them back later', (tester) async {
    await open(tester);
    await tap(tester, find.text('נועה'));
    expect(find.text('20.12'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/traveler_sheet.png'));

    await tap(tester, find.text('הסרה מהטיול'));
    expect(find.text('להסיר את נועה מהטיול?'), findsOneWidget);
    expect(find.text('2 משימות פתוחות יחזרו להיות של כולם.'), findsOneWidget);
    expect(find.text('יש חשבון פתוח'), findsNothing); // Not clear with three travelers.
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/traveler_remove.png'));
    await tap(tester, find.widgetWithText(OutlinedButton, 'ביטול'));
    expect(fake.calls, isEmpty);

    await tap(tester, find.text('נועה'));
    await tap(tester, find.text('הסרה מהטיול'));
    await tap(tester, find.widgetWithText(FilledButton, 'הסרה מהטיול'));
    expect(find.text('בטיול (2)'), findsOneWidget);
    expect(find.text('היו בטיול'), findsOneWidget);
    expect(find.text('נועה כבר לא בטיול'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/traveler_removed.png'));

    await tap(tester, find.widgetWithText(SnackBarAction, 'ביטול'));
    expect(find.text('בטיול (3)'), findsOneWidget);

    await tap(tester, find.text('נועה'));
    await tap(tester, find.text('הסרה מהטיול'));
    await tap(tester, find.widgetWithText(FilledButton, 'הסרה מהטיול'));
    await tap(tester, find.text('החזרה'));
    expect(fake.calls, ['remove no', 'restore no', 'remove no', 'restore no']);
  });

  testWidgets('someone who left is invited again, and a declined invitation says so', (tester) async {
    fake.members = [
      ...fake.members.take(2),
      Member(userId: 'no', displayName: 'נועה', email: 'noa@example.com', removedAt: DateTime(2026, 12, 21)),
    ];
    fake.restoreInvites = true;
    fake.declined = {'dana@example.com'};
    await open(tester);
    expect(find.text('ההזמנה נדחתה'), findsOneWidget);
    await tap(tester, find.text('החזרה'));
    expect(fake.calls, ['restore no']);
    expect(find.text('בטיול (2)'), findsOneWidget);
    expect(find.text('noa@example.com'), findsOneWidget);
    expect(find.text('מחכה לתשובה'), findsOneWidget);
  });

  testWidgets('a trip of two shows the open balance before removing', (tester) async {
    fake.members = [fake.members[0], fake.members[2]];
    await open(tester);
    await tap(tester, find.text('נועה'));
    await tap(tester, find.text('הסרה מהטיול'));
    expect(find.text('יש חשבון פתוח'), findsOneWidget);
    expect(find.textContaining('220'), findsOneWidget);
  });

  testWidgets('a failed removal says so and changes nothing', (tester) async {
    fake.fail = Exception('offline');
    await open(tester);
    await tap(tester, find.text('נועה'));
    await tap(tester, find.text('הסרה מהטיול'));
    await tap(tester, find.widgetWithText(FilledButton, 'הסרה מהטיול'));
    expect(find.text('זה לא נשמר. בדקו את החיבור ונסו שוב.'), findsOneWidget);
    expect(find.text('בטיול (3)'), findsOneWidget);
  });

  testWidgets('the organizer renames a traveler and hands the trip over', (tester) async {
    await open(tester);
    await tap(tester, find.text('מיכל לוי'));
    await tap(tester, find.text('שינוי השם בטיול'));
    await tester.enterText(find.byType(TextField), 'מיכל');
    await tap(tester, find.text('שמירה'));
    expect(find.text('מיכל'), findsOneWidget);

    await tap(tester, find.text('מיכל'));
    await tap(tester, find.text('העברת ניהול הטיול'));
    await tap(tester, find.widgetWithText(FilledButton, 'העברת ניהול הטיול'));
    expect(fake.calls, ['rename mi מיכל', 'transfer mi']);
    expect(find.text('ניהול הטיול עבר למיכל'), findsOneWidget);
    // No longer the organizer: others can't be removed.
    await tap(tester, find.text('נועה'));
    expect(find.text('הסרה מהטיול'), findsNothing);
  });

  testWidgets('a refused name says why', (tester) async {
    fake.fail = const PostgrestException(message: 'name not allowed');
    await open(tester);
    await tap(tester, find.text('מיכל לוי'));
    await tap(tester, find.text('שינוי השם בטיול'));
    await tester.enterText(find.byType(TextField), 'x');
    await tap(tester, find.text('שמירה'));
    expect(find.text('השם הזה כולל מילה פוגענית. בחרו שם אחר.'), findsOneWidget);
    expect(find.text('מיכל לוי'), findsOneWidget);
  });

  testWidgets('a companion can invite and leave, but not remove', (tester) async {
    fake.members = [fake.members[0], fake.members[1], Member(userId: 'no', displayName: 'נועה', removedAt: DateTime(2026, 12, 21))];
    await open(tester, me: 'mi');
    expect(find.text('עזיבת הטיול'), findsOneWidget);
    expect(find.text('היו בטיול'), findsNothing);
    await expectLater(find.byType(TravelersScreen), matchesGoldenFile('goldens/travelers_companion.png'));
    await tap(tester, find.text('שחר'));
    expect(find.text('הסרה מהטיול'), findsNothing);
    expect(find.text('שינוי השם בטיול'), findsNothing);
    expect(find.text('רק מי שמנהל את הטיול יכול להסיר נוסעים.'), findsOneWidget);
  });

  testWidgets('inviting checks the email and explains a refusal', (tester) async {
    await open(tester);
    await tap(tester, find.text('הוספת נוסעים'));
    await tester.enterText(find.byType(TextField), 'nope');
    await tap(tester, find.text('הזמנה'));
    expect(find.text('זה לא נראה כמו כתובת מייל.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'NOA@example.com');
    await tap(tester, find.text('הזמנה'));
    expect(find.text('המייל הזה כבר בטיול.'), findsOneWidget);
    fake.fail = const PostgrestException(message: 'removed by the organizer');
    await tester.enterText(find.byType(TextField), 'x@example.com');
    await tap(tester, find.text('הזמנה'));
    expect(find.textContaining('רק מי שמנהל יכול להחזיר'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/traveler_invite.png'));
    fake.fail = null;
    await tap(tester, find.text('הזמנה'));
    expect(find.text('ההזמנה נשמרה'), findsOneWidget);
    expect(find.text('x@example.com'), findsOneWidget);
  });

  testWidgets('the faces on הטיול open the travelers screen', (tester) async {
    final router = await open(tester, at: '/t/t1/home');
    await tap(tester, find.bySemanticsLabel('3 נוסעים, לרשימת הנוסעים'));
    expect(find.byType(TravelersScreen), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
  });

  testWidgets('losing the trip while it is open goes back to the trips list', (tester) async {
    final router = await open(tester, me: 'mi', at: '/t/t1/home');
    tripError = const TripGoneException('t1');
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first)).invalidate(tripDataProvider('t1'));
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    expect(find.text('הטיול הזה כבר לא זמין לך'), findsOneWidget);
  });

  testWidgets('English and large text on a narrow phone fit', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, locale: const Locale('en'), size: const Size(340, 700));
    expect(find.text('On the trip (3)'), findsOneWidget);
    await tap(tester, find.text('נועה'));
    await tester.ensureVisible(find.text('Remove from trip'));
    await tap(tester, find.text('Remove from trip'));
    expect(tester.takeException(), isNull);
  });

  test('former travelers keep their name on expenses and own no tasks', () {
    final members = [const Member(userId: 'sh', displayName: 'שחר'), Member(userId: 'no', accountName: 'נועה כהן', removedAt: DateTime(2026))];
    final ledger = Ledger(data: tripData, expenses: const [], members: members, me: 'sh');
    expect(ledger.nameOf(he, 'no'), 'נועה כהן');
    expect(ledger.active.map((m) => m.userId), ['sh']);
    expect(ownerOf(members, _checklist.items.first), isNull);
    expect(const Member(userId: 'x', displayName: ' ', email: 'dana@example.com').name, 'dana');
  });

  test('a trip that is gone is not read from the phone, and its copies are deleted', () async {
    final dir = await Directory.systemTemp.createTemp('cache');
    addTearDown(() => dir.delete(recursive: true));
    final cache = OfflineCache(root: () async => dir);
    await cache.write('u', 'trip-t1', {'a': 1});
    await cache.write('u', 'expenses-t1', [1]);
    await cache.write('u', 'trip-t2', {'a': 2});
    final container = ProviderContainer(overrides: [offlineCacheProvider.overrideWithValue(cache)]);
    addTearDown(container.dispose);
    final p = FutureProvider<Object?>(
      (ref) => readThrough(ref, user: 'u', key: 'trip-t1', fetch: () async => throw const TripGoneException('t1'), parse: (j) => j),
      retry: (_, _) => null,
    );
    await expectLater(container.read(p.future), throwsA(isA<TripGoneException>()));
    expect(await cache.read('u', 'trip-t1'), isNull);
    expect(await cache.read('u', 'expenses-t1'), isNull);
    expect(await cache.read('u', 'trip-t2'), {'a': 2});
  });
}
