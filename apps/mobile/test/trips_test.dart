import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/destinations.dart';
import 'package:trips/src/data/live_sync.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/trip_actions.dart';
import 'package:trips/src/router.dart';
import 'package:trips/src/theme.dart';

import 'package:trips/src/trips/new_trip_screen.dart';
import 'package:trips/src/trips/trips_screen.dart';

import 'helpers.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('Rubik');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
  }
  await loader.load();
  await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

final _db = SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false));

const _budapest = Destination(
  name: 'בודפשט', countryCode: 'HU', lat: 47.4984, lng: 19.0404, bbox: [18.803, 47.338, 19.278, 47.658],
  timezone: 'Europe/Budapest', region: 'הונגריה', localCurrency: 'HUF',
);
const _vienna = Destination(
  name: 'וינה', countryCode: 'AT', lat: 48.2085, lng: 16.3721, bbox: [16.132, 48.049, 16.612, 48.369],
  timezone: 'Europe/Vienna', region: 'אוסטריה', localCurrency: 'EUR',
);

class _FakeSearch extends DestinationSearch {
  @override
  Future<List<Destination>> search(String query, {required String language}) async => query.startsWith('ב') ? [_budapest] : [_vienna];
}

class _FakeActions extends TripActions {
  _FakeActions() : super(_db);

  Map<String, Object?>? created;

  @override
  Future<(String, List<String>)> createTrip({
    required String name,
    required DateTime start,
    required DateTime end,
    required List<Destination> stops,
    required String destination,
    required String localCurrency,
    String homeCurrency = 'ILS',
    List<String> invite = const [],
  }) async {
    created = {'name': name, 'start': start, 'end': end, 'stops': stops.map((s) => s.name).toList(), 'local': localCurrency, 'invite': invite};
    return ('new1', <String>[]);
  }
}

final _rome = Trip(id: 't0', name: 'רומא', startDate: DateTime(2026, 5, 4), endDate: DateTime(2026, 5, 9), destination: 'רומא');
final _bv = Trip(
  id: 't2', name: 'בודפשט ווינה', startDate: DateTime(2027, 3, 12), endDate: DateTime(2027, 3, 19),
  destination: 'בודפשט ווינה', stops: const ['בודפשט', 'וינה'], countryCodes: const ['HU', 'AT'],
);

Widget _app(GoRouter router, {List<Trip> trips = const [], TripActions? actions}) => ProviderScope(
  overrides: [
    supabaseProvider.overrideWithValue(_db),
    tripsProvider.overrideWith((ref) async => trips),
    deletedTripsProvider.overrideWith((ref) async => const []),
    tripDataProvider.overrideWith((ref, id) async => tripData),
    tripLiveProvider.overrideWith((ref, id) {}),
    destinationSearchProvider.overrideWithValue(_FakeSearch()),
    if (actions != null) tripActionsProvider.overrideWithValue(actions),
  ],
  child: MaterialApp.router(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    locale: const Locale('he'),
    supportedLocales: const [Locale('he')],
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    routerConfig: router,
  ),
);

void main() {
  setUpAll(_loadFonts);

  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  test('Open-Meteo results become destinations with flag, money and box', () {
    final found = parseDestinations({
      'results': [
        {'name': 'בודפשט', 'latitude': 47.49835, 'longitude': 19.04045, 'country_code': 'HU', 'country': 'הונגריה', 'admin1': 'בודפשט', 'timezone': 'Europe/Budapest'},
        {'name': 'בלי אזור זמן', 'latitude': 1, 'longitude': 1, 'country_code': 'XX'},
      ],
    });
    expect(found, hasLength(1));
    expect(found.single.region, 'הונגריה');
    expect(found.single.localCurrency, 'HUF');
    expect(found.single.bbox, [18.804, 47.338, 19.277, 47.658]);
    expect(flagEmoji('HU'), '🇭🇺');
    expect(joinNames(he, ['לונדון', 'מנצ׳סטר', 'ליברפול']), 'לונדון, מנצ׳סטר וליברפול');
    expect(unionBox([_budapest, _vienna]), [16.132, 47.338, 19.278, 48.369]);
  });

  testWidgets('no trips: a welcome with a New trip button that opens the wizard', (tester) async {
    await phone(tester);
    final router = buildRouter(signedIn: () => true);
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();
    expect(find.text('עוד אין כאן טיולים'), findsOneWidget);
    expect(find.text('מחכים להזמנה?'), findsOneWidget);
    await expectLater(find.byType(TripsScreen), matchesGoldenFile('goldens/trips_empty.png'));

    await tester.tap(find.text('טיול חדש'));
    await tester.pumpAndSettle();
    expect(find.byType(NewTripScreen), findsOneWidget);
  });

  testWidgets('trips: coming ones as cards, past ones below, and a New trip tile', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(buildRouter(signedIn: () => true), trips: [_rome, _bv]));
    await tester.pumpAndSettle();
    expect(find.text('קרוב'), findsOneWidget);
    expect(find.text('היו'), findsOneWidget);
    expect(find.text('טיול חדש'), findsOneWidget);
    await expectLater(find.byType(TripsScreen), matchesGoldenFile('goldens/trips.png'));
  });

  testWidgets('the wizard asks where, when and who, then creates the trip and opens it', (tester) async {
    await phone(tester);
    final actions = _FakeActions();
    final router = buildRouter(signedIn: () => true, initialLocation: '/new');
    await tester.pumpWidget(_app(router, actions: actions));
    await tester.pumpAndSettle();

    final next = find.widgetWithText(FilledButton, 'הבא: מתי?');
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    await tester.enterText(find.byType(TextField).first, 'בוד');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('הונגריה'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'וינ');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('אוסטריה'));
    await tester.pumpAndSettle();
    expect(find.text('טיול לבודפשט ווינה'), findsOneWidget);
    expect(find.textContaining('מטבע מקומי HUF'), findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await expectLater(find.byType(NewTripScreen), matchesGoldenFile('goldens/new_trip_where.png'));

    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('מתי?'), findsOneWidget);
    // Months forward to March 2027 from the device clock's month.
    for (var i = 0; i < 40 && find.text('מרץ 2027').evaluate().isEmpty; i++) {
      await tester.tap(find.byTooltip('החודש הבא'));
      await tester.pump();
    }
    await tester.tap(find.text('12'));
    await tester.pump();
    await tester.tap(find.text('19'));
    await tester.pumpAndSettle();
    expect(find.text('8 ימים, 7 לילות'), findsOneWidget);
    await expectLater(find.byType(NewTripScreen), matchesGoldenFile('goldens/new_trip_when.png'));

    await tester.tap(find.text('הבא: מי מצטרף?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Michal@Example.com ');
    await tester.pumpAndSettle();
    expect(find.text('michal@example.com'), findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await expectLater(find.byType(NewTripScreen), matchesGoldenFile('goldens/new_trip_who.png'));

    await tester.tap(find.text('יוצאים לדרך'));
    await tester.pumpAndSettle();
    expect(actions.created, {
      'name': 'טיול לבודפשט ווינה',
      'start': DateTime(2027, 3, 12),
      'end': DateTime(2027, 3, 19),
      'stops': ['בודפשט', 'וינה'],
      'local': 'HUF',
      'invite': ['michal@example.com'],
    });
    expect(router.routerDelegate.currentConfiguration.uri.path, '/t/new1/home');
  });

  testWidgets("the trip's name on לו״ז opens the trip switcher", (tester) async {
    await phone(tester);
    final router = buildRouter(signedIn: () => true, initialLocation: '/t/t1/today');
    await tester.pumpWidget(_app(router, trips: [_rome, trip, _bv]));
    await tester.pumpAndSettle();

    await tester.tap(find.text(trip.name));
    await tester.pumpAndSettle();
    expect(find.text('הטיולים שלך'), findsOneWidget);
    expect(find.textContaining('פתוח עכשיו'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/trip_switcher.png'));

    await tester.tap(find.text('רומא'));
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/t/t0/home');
  });
}
