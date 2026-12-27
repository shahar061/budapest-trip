import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/invitations.dart';
import 'package:trips/src/data/expenses.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/safety.dart';
import 'package:trips/src/data/web_api.dart';
import 'package:trips/src/notifications/countdown_service.dart' show prefsProvider;
import 'package:trips/src/safety/blocked_screen.dart';
import 'package:trips/src/safety/report_sheet.dart';
import 'package:trips/src/safety/terms.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/trips/invitation_card.dart';
import 'package:trips/src/trips/trips_screen.dart';

final _db = SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false));

final _barcelona = Invitation(
  tripId: 't9',
  tripName: 'ברצלונה באביב',
  startDate: DateTime(2027, 4, 22),
  endDate: DateTime(2027, 4, 27),
  travelers: 3,
  inviterId: 'no',
  inviterName: 'נועה לוי',
  inviterEmail: 'noa.levi@example.com',
);

final _budapest = Trip(id: 't1', name: 'בודפשט', startDate: DateTime(2027, 3, 13), endDate: DateTime(2027, 3, 17), destination: 'הונגריה');

/// Invitations and blocks kept in memory, changed as the database would.
class _Safety extends SafetyActions {
  _Safety(this.invitations) : super(_db);

  List<Invitation> invitations;
  List<BlockedPerson> blocked = [];
  final calls = <String>[];
  bool fail = false;

  void _call(String s) {
    calls.add(s);
    if (fail) throw const PostgrestException(message: 'no such invitation');
  }

  @override
  Future<void> accept(String tripId) async {
    _call('accept $tripId');
    invitations = [];
  }

  @override
  Future<void> decline(String tripId, {bool undo = false}) async {
    _call('${undo ? 'undo' : 'decline'} $tripId');
    invitations = undo ? [_barcelona] : [];
  }

  @override
  Future<void> report({required String tripId, required ReportKind kind, String? itemId, required ReportReason reason, String details = ''}) async =>
      _call('report $tripId ${kind.name} $itemId ${reason.name} $details'.trim());

  @override
  Future<void> block(String userId, {List<String> remove = const [], List<String> leave = const []}) async {
    _call('block $userId remove $remove leave $leave');
    invitations = [...invitations.where((i) => i.inviterId != userId)];
    blocked = [BlockedPerson(userId: userId, name: 'נועה לוי', since: DateTime(2026, 12, 27))];
  }

  @override
  Future<void> unblock(String userId) async {
    _call('unblock $userId');
    blocked = [];
  }
}

class _Terms extends TermsNotifier {
  @override
  TermsState build() => TermsState.ask;

  @override
  Future<bool> agree() async {
    state = TermsState.clear;
    return true;
  }
}

void main() {
  setUpAll(() async {
    final loader = FontLoader('Rubik');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      loader.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
    }
    await loader.load();
    await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  late _Safety safety;
  final alerts = <String>[];
  setUp(() {
    safety = _Safety([_barcelona]);
    alerts.clear();
  });

  Future<void> open(WidgetTester tester, {String at = '/', List<Trip>? trips, Widget? home, String lang = 'he', String me = 'sh', Size size = const Size(390, 844)}) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'language': lang});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseProvider.overrideWithValue(_db),
          prefsProvider.overrideWithValue(prefs),
          currentUserIdProvider.overrideWithValue(me),
          tripsProvider.overrideWith((ref) async => trips ?? [_budapest]),
          deletedTripsProvider.overrideWith((ref) async => const []),
          safetyActionsProvider.overrideWithValue(safety),
          webApiProvider.overrideWithValue(
            WebApi(() async => 'token-1', baseUrl: 'https://trips.test', client: MockClient((r) async {
              alerts.add(r.url.path);
              return http.Response('', 500); // A failed alert doesn't show.
            })),
          ),
          invitationsProvider.overrideWith((ref) async => safety.invitations),
          blockedPeopleProvider.overrideWith((ref) async => safety.blocked),
          tripsInCommonProvider.overrideWith(
            (ref, id) async => const [
              TripInCommon(id: 't1', name: 'בודפשט', organizerId: 'sh', organizerName: 'שחר'),
              TripInCommon(id: 't2', name: 'ליסבון', organizerId: 'no', organizerName: 'נועה'),
            ],
          ),
          membersProvider.overrideWith(
            (ref, id) async => const [
              Member(userId: 'sh', displayName: 'שחר', organizer: true),
              Member(userId: 'no', displayName: 'נועה'),
            ],
          ),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: GoRouter(
            initialLocation: at,
            routes: [
              GoRoute(path: '/', builder: (context, state) => home ?? TripsScreen(now: DateTime(2027, 3, 1))),
              GoRoute(path: '/settings/blocked', builder: (context, state) => const BlockedScreen()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> golden(String name) => expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));

  testWidgets('an invitation waits on top of the trips, and opens with its details', (tester) async {
    await open(tester);
    expect(find.text('הזמנות'), findsOneWidget);
    await golden('invitation');
    await tap(tester, 'ברצלונה באביב');
    expect(find.text('noa.levi@example.com'), findsOneWidget);
    expect(find.text('בטיול הזה יש מישהו שחסמת.'), findsNothing);
    await golden('invitation_details');
    expect(safety.calls, isEmpty);
    await tap(tester, 'הצטרפות לטיול');
    expect(safety.calls, ['accept t9']);
    expect(find.byType(InvitationCard), findsNothing);
    expect(find.text('ברצלונה באביב ברשימת הטיולים שלך'), findsOneWidget);
  });

  testWidgets('declining can be undone, also after the card is gone', (tester) async {
    await open(tester);
    await tap(tester, 'לא, תודה');
    expect(find.byType(InvitationCard), findsNothing);
    await tap(tester, 'ביטול');
    expect(safety.calls, ['decline t9', 'undo t9']);
    expect(find.byType(InvitationCard), findsOneWidget);
  });

  testWidgets('a failed answer says so and keeps the card', (tester) async {
    safety.fail = true;
    await open(tester);
    await tap(tester, 'הצטרפות');
    expect(find.text('זה לא נשמר. בדקו את החיבור ונסו שוב.'), findsOneWidget);
    expect(find.byType(InvitationCard), findsOneWidget);
  });

  testWidgets('someone new sees the invitation first', (tester) async {
    await open(tester, trips: const []);
    expect(find.text('מחכה לך הזמנה'), findsOneWidget);
    expect(find.text('עוד אין כאן טיולים'), findsNothing);
    await golden('invitation_new');
  });

  testWidgets('warns when someone they blocked is on the trip', (tester) async {
    safety.invitations = [
      Invitation(tripId: 't9', tripName: 'רומא', startDate: DateTime(2027, 4, 22), endDate: DateTime(2027, 4, 27), travelers: 1, blockedOnTrip: true),
    ];
    await open(tester);
    await tap(tester, 'רומא');
    expect(find.text('בטיול הזה יש מישהו שחסמת.'), findsOneWidget);
  });

  testWidgets('reports an invitation, then blocks whoever sent it, trip by trip', (tester) async {
    await open(tester);
    await tap(tester, 'ברצלונה באביב');
    await tap(tester, 'דיווח או חסימה');
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'שליחת הדיווח')).onPressed, isNull);
    await tap(tester, 'הטרדה או איומים');
    await tester.enterText(find.byType(TextField), 'שוב ושוב');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await golden('report');
    await tap(tester, 'שליחת הדיווח');
    expect(safety.calls, ['report t9 invite null harassment שוב ושוב']);
    expect(alerts, ['/api/reports/alert']);
    expect(find.text('תודה, הדיווח נשלח'), findsOneWidget);
    await golden('report_sent');

    await tap(tester, 'חסימת נועה לוי');
    await golden('block');
    await tap(tester, 'להישאר'); // Stay on Lisbon with them; leave Budapest's removal as it is.
    await tap(tester, 'חסימה');
    expect(safety.calls.last, 'block no remove [t1] leave []');
    expect(find.byType(InvitationCard), findsNothing);
  });

  testWidgets('settings list the people blocked, and unblock them', (tester) async {
    safety.blocked = [BlockedPerson(userId: 'no', name: 'נועה לוי', since: DateTime(2026, 12, 27))];
    await open(tester, at: '/settings/blocked');
    expect(find.text('בחסימה מ־27.12'), findsOneWidget);
    await golden('blocked');
    await tap(tester, 'ביטול חסימה');
    expect(safety.calls, ['unblock no']);
    expect(find.textContaining('אין אנשים שחסמת'), findsOneWidget);
  });

  testWidgets('report shows only on what someone else added', (tester) async {
    Widget button(String? by) => Scaffold(
      body: ReportButton(key: ValueKey(by), tripId: 't1', kind: ReportKind.place, itemId: 'p1', userId: by),
    );
    await open(tester, home: button('sh'));
    expect(find.text('דיווח על התוכן'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await open(tester, home: button('no'));
    await tap(tester, 'דיווח על התוכן');
    await tap(tester, 'משהו אחר');
    await tap(tester, 'שליחת הדיווח');
    expect(safety.calls, ['report t1 place p1 other']);
  });

  testWidgets('the terms cover the app until they are agreed to', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final terms = _Terms();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [supabaseProvider.overrideWithValue(_db), prefsProvider.overrideWithValue(prefs), termsProvider.overrideWith(() => terms)],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => TermsGate(child: child!),
          home: const Text('the app'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('the app').hitTestable(), findsNothing);
    await tap(tester, 'Agree and continue');
    expect(find.byType(TermsScreen), findsNothing);
    expect(find.text('the app').hitTestable(), findsOneWidget);
  });

  testWidgets('English and large text on a narrow phone fit', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, lang: 'en', size: const Size(340, 700));
    await tap(tester, 'ברצלונה באביב');
    await tap(tester, 'Report or block');
    await tap(tester, 'Something else');
    await tap(tester, 'Send report');
    await tap(tester, 'Block נועה לוי');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the terms, in both languages', (tester) async {
    await open(tester, home: const TermsScreen());
    await golden('terms');
    await tester.pumpWidget(const SizedBox());
    await open(tester, home: const TermsScreen(), lang: 'en');
    expect(find.text('Agree and continue'), findsOneWidget);
    // Not signed in here, so it can't be saved: it says so and stays.
    await tap(tester, 'Agree and continue');
    expect(find.text("That wasn't saved. Check your connection and try again."), findsOneWidget);
  });
}
