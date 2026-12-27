import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/add/add_place_sheet.dart';
import 'package:trips/src/data/maps_link.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/place_search.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/web_api.dart';
import 'package:trips/src/imports/imports_screen.dart';
import 'package:trips/src/map/map_canvas.dart';
import 'package:trips/src/map/map_focus.dart';
import 'package:trips/src/map/map_screen.dart';
import 'package:trips/src/place/mini_map.dart';
import 'package:trips/src/place/place_sheet.dart';
import 'package:trips/src/theme.dart';

import 'helpers.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('Rubik');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
  }
  await loader.load();
  await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

/// The web app's API, answered by [handler] instead of the network.
WebApi _api(Future<http.Response> Function(http.Request) handler) =>
    WebApi(() async => 'token-1', client: MockClient(handler), baseUrl: 'https://trips.test');

http.Response _json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

Widget _app(Widget child, {List overrides = const [], TripData? data}) => ProviderScope(
      overrides: [
        supabaseProvider.overrideWithValue(SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false))),
        tripDataProvider.overrideWith((ref, id) async => data ?? tripData),
        ...overrides,
      ],
      child: MaterialApp(
        theme: buildTheme(),
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      ),
    );

/// Stands in for the native map: lists what it was asked to draw.
Widget _fakeCanvas({
  required ({double lat, double lng})? center,
  required List<MapPin> pins,
  required bool route,
  required int? selected,
  required MapFocus? focus,
  required ValueChanged<int> onPinTap,
}) =>
    ColoredBox(
      color: const Color(0xFFE8EEF2),
      child: Center(
        child: Text(
          '${route ? 'route' : 'pool'}:${pins.map((p) => p.number ?? p.place.id).join(',')} sel:$selected${focus == null ? '' : ' focus:${focus.placeId}'}',
          key: const Key('canvas'),
          textDirection: TextDirection.ltr,
        ),
      ),
    );

String _canvas(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('canvas'))).data!;

void main() {
  setUpAll(_loadFonts);

  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  group('maps links', () {
    test('read the pin, a query or the map center', () {
      final pin = parseMapsLink('https://www.google.com/maps/place/Szimpla+Kert/@47.49,19.06,17z/data=!3m1!4b1!3d47.4970!4d19.0633');
      expect(pin?.lat, 47.4970);
      expect(pin?.lng, 19.0633);
      expect(pin?.name, 'Szimpla Kert');
      expect(parseMapsLink('https://maps.google.com/?q=47.5,19.04')?.lng, 19.04);
      expect(parseMapsLink('https://www.google.com/maps/@47.1,19.2,15z')?.lat, 47.1);
      expect(parseMapsLink('https://example.com/nothing'), isNull);
    });

    test('short share links need the server', () {
      expect(isShortMapsLink('https://maps.app.goo.gl/abc'), isTrue);
      expect(isShortMapsLink('https://www.google.com/maps/@1,2'), isFalse);
    });
  });

  test('a new stop goes after the day\'s last one', () {
    expect(tripData.nextSortOrder(DateTime(2027, 3, 14)), 1003);
    expect(tripData.nextSortOrder(DateTime(2027, 3, 16)), 1000);
    expect(isoDay(DateTime(2027, 3, 4)), '2027-03-04');
  });

  group('web API', () {
    test('sends the access token and reads results', () async {
      late http.Request seen;
      final api = _api((r) async {
        seen = r;
        return _json({
          'results': [
            {'name': 'Szimpla Kert', 'address': 'Kazinczy u. 14', 'lat': 47.497, 'lng': 19.063, 'ref': 'osm:node/1'},
          ],
        });
      });
      final results = await api.searchPlaces('t1', 'szimpla');
      expect(seen.headers['Authorization'], 'Bearer token-1');
      expect(seen.url.toString(), 'https://trips.test/api/trips/t1/places/search?q=szimpla&by=name');
      expect(results.single.address, 'Kazinczy u. 14');
    });

    test('shows the server\'s own message on failure', () async {
      final api = _api((r) async => _json({'error': 'זה לא נראה כמו קישור.'}, 400));
      expect(() => api.importLink('t1', 'https://x.test'), throwsA(isA<WebApiException>().having((e) => e.message, 'message', 'זה לא נראה כמו קישור.')));
    });

    test('a full maps link resolves without a call', () async {
      final api = _api((r) async => throw StateError('no call expected'));
      final p = await api.resolveMapsLink('t1', 'https://maps.google.com/?q=47.5,19.04');
      expect(p.lat, 47.5);
    });
  });

  testWidgets('the map shows today\'s stops in order, then the whole pool', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(MapScreen(tripId: 't1', now: DateTime(2027, 3, 14, 10), canvas: _fakeCanvas)));
    await tester.pumpAndSettle();

    expect(_canvas(tester), 'route:1,2,3 sel:0');
    expect(find.text('מצודת הדייגים'), findsOneWidget);
    await expectLater(find.byType(MapScreen), matchesGoldenFile('goldens/map.png'));

    await tester.drag(find.byType(PageView), const Offset(300, 0)); // RTL: the next card is to the left
    await tester.pumpAndSettle();
    expect(_canvas(tester), 'route:1,2,3 sel:1');

    await tester.tap(find.text('יום 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('כל המאגר').last);
    await tester.pumpAndSettle();
    expect(_canvas(tester), 'pool:p1,p2,p3 sel:0'); // השוק הגדול has no location
  });

  test('a selected pin grows and keeps its color', () {
    for (final route in [true, false]) {
      for (final place in tripData.places.where((p) => p.hasLocation)) {
        final idle = pinCircle(MapPin(place: place), route: route, selected: false);
        final selected = pinCircle(MapPin(place: place), route: route, selected: true);
        expect(selected.circleColor, idle.circleColor);
        expect(selected.circleRadius, greaterThan(idle.circleRadius!));
      }
    }
  });

  testWidgets('tapping a map card opens the place\'s details with a Google Maps link', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(
      MapScreen(tripId: 't1', now: DateTime(2027, 3, 14, 10), canvas: _fakeCanvas),
      overrides: [miniMapProvider.overrideWithValue((lat, lng) => Text('map $lat,$lng'))],
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('מצודת הדייגים'));
    await tester.pumpAndSettle();
    expect(find.byType(PlaceSheet), findsOneWidget);
    expect(find.text('פתיחה בגוגל מפות'), findsOneWidget);
  });

  testWidgets('categories narrow the pins, and a day\'s stops keep their numbers', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(MapScreen(tripId: 't1', now: DateTime(2027, 3, 14, 10), canvas: _fakeCanvas)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('map-category-baths')));
    await tester.pumpAndSettle();
    expect(_canvas(tester), 'route:2 sel:0');
    await tester.tap(find.byKey(const ValueKey('map-category-sight')));
    await tester.pumpAndSettle();
    expect(_canvas(tester), 'route:1,2 sel:0');
    expect(find.text('2 מתוך 3 מקומות'), findsOneWidget);
    await expectLater(find.byType(MapScreen), matchesGoldenFile('goldens/map_filtered.png'));

    // A day with nothing located still offers the way back.
    await tester.tap(find.text('ניקוי'));
    await tester.pumpAndSettle();
    expect(_canvas(tester), 'route:1,2,3 sel:0');
    expect(find.text('ניקוי'), findsNothing);
  });

  testWidgets('searching the map goes to the picked place, outside the day and the filter too', (tester) async {
    await phone(tester);
    final data = TripData(trip: trip, places: places, items: items.where((i) => i.placeId != 'p3').toList());
    await tester.pumpWidget(_app(
      MapScreen(tripId: 't1', now: DateTime(2027, 3, 14, 10), canvas: _fakeCanvas),
      data: data,
      overrides: [miniMapProvider.overrideWithValue((lat, lng) => Text('map $lat,$lng'))],
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('map-category-baths')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'KAZINCZY');
    await tester.pumpAndSettle();
    expect(_canvas(tester), 'pool:p3 sel:null');
    await tester.tap(find.text('סימפלה קרט'));
    await tester.pumpAndSettle();
    expect(_canvas(tester), 'pool:p1,p2,p3 sel:2 focus:p3');
    expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 2);

    // A stop of the day stays in the day.
    await tester.tap(find.text('כל המאגר'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('יום 2 · 14.3'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), "סצ'");
    await tester.pumpAndSettle();
    await expectLater(find.byType(MapScreen), matchesGoldenFile('goldens/map_search.png'));
    await tester.tap(find.textContaining('סצ׳ני', findRichText: true));
    await tester.pumpAndSettle();
    expect(_canvas(tester), 'route:1,2 sel:1 focus:p2');

    // No location: its details open instead.
    await tester.enterText(find.byType(TextField), 'השוק');
    await tester.pumpAndSettle();
    expect(find.textContaining('בלי מיקום'), findsOneWidget);
    await tester.tap(find.textContaining('השוק הגדול', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.byType(PlaceSheet), findsOneWidget);
  });

  testWidgets('a search with no match says so, and clearing it brings the day back', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(MapScreen(tripId: 't1', now: DateTime(2027, 3, 14, 10), canvas: _fakeCanvas)));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(300, 0));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'פיצה');
    await tester.pumpAndSettle();
    expect(find.text('לא מצאנו בטיול מקום כזה.'), findsOneWidget);
    await tester.tap(find.byTooltip('ניקוי החיפוש'));
    await tester.pumpAndSettle();
    expect(_canvas(tester), 'route:1,2,3 sel:1');
    expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 1);
  });

  testWidgets('picking a day from the search bar', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(MapScreen(tripId: 't1', now: DateTime(2027, 3, 14, 10), canvas: _fakeCanvas)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('יום 2'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/map_days.png'));
  });

  test('a filtered-out stop breaks the day\'s line', () {
    MapPin pin(int n) => MapPin(place: places.first, number: n);
    List<List<int?>> runs(List<int> ns) =>
        [for (final r in stopRuns([for (final n in ns) pin(n)])) [for (final p in r) p.number]];
    expect(runs([1, 2, 3]), [[1, 2, 3]]);
    expect(runs([1, 3, 4]), [[3, 4]]);
    expect(runs([1, 3]), isEmpty);
    expect(runs([]), isEmpty);
  });

  test('search ignores case and accents, and puts name matches first', () {
    const bath = Place(id: 'a', name: 'Széchenyi', category: PlaceCategory.baths);
    const cafe = Place(id: 'b', name: 'Café', category: PlaceCategory.food, address: 'Szechenyi ter 1');
    expect(searchPlaces([cafe, bath], 'szechenyi', he).map((p) => p.id), ['a', 'b']);
    expect(searchPlaces([cafe, bath], 'מרחצ', he).map((p) => p.id), ['a']);
    expect(searchPlaces([cafe, bath], '  ', he), isEmpty);
  });

  testWidgets('a day without located stops says so', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(MapScreen(tripId: 't1', now: DateTime(2027, 3, 15, 10), canvas: _fakeCanvas)));
    await tester.pumpAndSettle();
    expect(find.textContaining('אין ביום הזה מקומות עם מיקום'), findsOneWidget);
  });

  testWidgets('adding a place: search, pick a result, choose a day', (tester) async {
    await phone(tester);
    final api = _api((r) async => _json({
          'results': [
            {'name': 'Szimpla Kert', 'address': 'Kazinczy u. 14, Budapest', 'lat': 47.499, 'lng': 19.067, 'ref': 'osm:node/1'},
            {'name': 'Szimpla Farmers Market', 'address': null, 'lat': 47.4971, 'lng': 19.0634, 'ref': 'osm:node/2'},
          ],
        }));
    await tester.pumpWidget(_app(const Scaffold(body: AddPlaceSheet(tripId: 't1')), overrides: [webApiProvider.overrideWithValue(api)]));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'szimpla');
    await tester.tap(find.byTooltip('חיפוש'));
    await tester.pumpAndSettle();
    expect(find.text('Szimpla Farmers Market'), findsOneWidget);

    await tester.tap(find.text('Szimpla Kert'));
    await tester.pumpAndSettle();
    expect(find.text('Kazinczy u. 14, Budapest'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'ברים'));
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'יום 2 · 14.3'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'יום 2 · 14.3'));
    await tester.pumpAndSettle();
    expect(find.text('הוספה ליום'), findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await expectLater(find.byType(AddPlaceSheet), matchesGoldenFile('goldens/add_place.png'));
  });

  testWidgets('a search result opens in Google Maps without being picked', (tester) async {
    await phone(tester);
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final opened = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') opened.add((call.arguments as Map)['url'] as String);
      return true;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    final api = _api((r) async => _json({
          'results': [
            {'name': 'Szimpla Kert', 'address': 'Kazinczy u. 14, 1075 Budapest, Magyarország', 'lat': 47.497, 'lng': 19.063, 'ref': 'osm:node/1'},
            {'name': 'Szimpla Farmers Market', 'address': null, 'lat': 47.4971, 'lng': 19.0634, 'ref': 'osm:node/2'},
          ],
        }));
    await tester.pumpWidget(_app(const Scaffold(body: AddPlaceSheet(tripId: 't1')), overrides: [webApiProvider.overrideWithValue(api)]));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'szimpla');
    await tester.tap(find.byTooltip('חיפוש'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('פתיחה בגוגל מפות').last);
    await tester.pumpAndSettle();
    expect(Uri.parse(opened.single).queryParameters['query'], 'Szimpla Farmers Market, בודפשט');
    expect(find.text('Szimpla Kert'), findsOneWidget); // still choosing
    expect(find.text('Szimpla Farmers Market'), findsOneWidget);
    await expectLater(find.byType(AddPlaceSheet), matchesGoldenFile('goldens/add_place_results.png'));
  });

  testWidgets('a ready import lists its places, new ones chosen', (tester) async {
    await phone(tester);
    final detail = ImportDetail(
      VideoImport(
        id: 'v1',
        status: 'ready',
        createdAt: DateTime(2027, 3, 1),
        url: 'https://www.tiktok.com/@budapest/video/1',
        platform: 'tiktok',
        title: '5 מקומות שחייבים בבודפשט',
        summary: 'סיבוב ברובע היהודי: בר חורבות, מאפה ארובה ושוק איכרים.',
      ),
      const [
        Candidate(id: 'c1', videoId: 'v1', name: 'Szimpla', matchedName: 'Szimpla Kert', category: PlaceCategory.nightlife, status: 'pending', address: 'Kazinczy u. 14', lat: 47.497, lng: 19.063, quote: 'הבר הכי מפורסם בעיר'),
        Candidate(id: 'c2', videoId: 'v1', name: 'Kürtőskalács', category: PlaceCategory.food, status: 'pending'),
        Candidate(id: 'c3', videoId: 'v1', name: 'Great Market Hall', category: PlaceCategory.market, status: 'accepted', lat: 47.487, lng: 19.058),
      ],
    );
    await tester.pumpWidget(_app(
      const ImportScreen(tripId: 't1', importId: 'v1'),
      overrides: [importDetailProvider.overrideWith((ref, id) => Stream.value(detail))],
    ));
    await tester.pumpAndSettle();

    expect(find.text('מצאנו 3 מקומות'), findsOneWidget);
    expect(find.text('עדכון מקום אחד והוספת 1'), findsOneWidget); // Szimpla is in the pool, in Hebrew
    expect(find.text('במאגר'), findsOneWidget);
    await expectLater(find.byType(ImportScreen), matchesGoldenFile('goldens/import.png'));

    await tester.tap(find.text('Kürtőskalács'));
    await tester.pumpAndSettle();
    expect(find.text('עדכון מקום אחד'), findsOneWidget);
  });

  testWidgets('an import read from the caption only says so', (tester) async {
    await phone(tester);
    final detail = ImportDetail(VideoImport(id: 'v1', createdAt: DateTime(2026, 12), status: 'ready', platform: 'tiktok', url: 'https://vt.tiktok.com/x/', error: 'מהכיתוב'), const []);
    await tester.pumpWidget(_app(
      const ImportScreen(tripId: 't1', importId: 'v1'),
      overrides: [importDetailProvider.overrideWith((ref, id) => Stream.value(detail))],
    ));
    await tester.pumpAndSettle();
    expect(find.text('המקומות נמצאו מהכיתוב של הפוסט, לא מהסרטון עצמו.'), findsOneWidget);
    expect(find.text('לצפייה בטיקטוק'), findsOneWidget); // the original post stays one tap away
  });

  testWidgets('a running import shows its step', (tester) async {
    await phone(tester);
    final detail = ImportDetail(VideoImport(id: 'v2', status: 'extracting', createdAt: DateTime(2027, 3, 1), platform: 'article', url: 'https://example.com/budapest'), const []);
    await tester.pumpWidget(_app(
      const ImportScreen(tripId: 't1', importId: 'v2'),
      overrides: [importDetailProvider.overrideWith((ref, id) => Stream.value(detail))],
    ));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('מחפשים מקומות…'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });
}
