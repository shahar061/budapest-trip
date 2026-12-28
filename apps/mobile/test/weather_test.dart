import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/checklist.dart';
import 'package:trips/src/data/cover.dart';
import 'package:trips/src/data/documents.dart';
import 'package:trips/src/data/expenses.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/offline_cache.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/stays.dart';
import 'package:trips/src/data/weather.dart';
import 'package:trips/src/home/home_screen.dart';
import 'package:trips/src/notifications/countdown_service.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/today/today_screen.dart';
import 'package:trips/src/today/trip_hero.dart';
import 'package:trips/src/travelers/traveler_faces.dart';
import 'package:trips/src/weather/weather_look.dart';
import 'package:trips/src/weather/weather_sheet.dart';

import 'helpers.dart';

/// An Open-Meteo answer for 16 days from [from]. Every day is 3° to −2°; [wet] days ("yyyy-mm-dd")
/// have snow (or [code]) reported at 19:00 to 22:00, which is what falls from 18:00 to 22:00.
Map<String, dynamic> answer(DateTime from, {Set<String> wet = const {}, int code = 73, int warmer = 0}) {
  final days = [for (var i = 0; i < 16; i++) DateTime(from.year, from.month, from.day + i)];
  int temp(int h) => warmer + (h < 7 ? -2 : h < 12 ? 1 : h < 15 ? 3 : h < 18 ? 1 : -2);
  bool falls(DateTime d, int h) => wet.contains(isoDay(d)) && h >= 19 && h <= 22;
  Iterable<(DateTime, int)> hours() sync* {
    for (final d in days) {
      for (var h = 0; h < 24; h++) {
        yield (d, h);
      }
    }
  }

  return {
    'daily': {
      'time': [for (final d in days) isoDay(d)],
      'weather_code': [for (final (i, d) in days.indexed) wet.contains(isoDay(d)) ? code : [0, 2, 3][i % 3]],
      'temperature_2m_max': [for (final _ in days) 3.2 + warmer],
      'temperature_2m_min': [for (final _ in days) -2.4 + warmer],
      'sunset': [for (final d in days) '${isoDay(d)}T17:46'],
      'wind_speed_10m_max': [for (final _ in days) 21.7],
    },
    'hourly': {
      'time': [for (final (d, h) in hours()) '${isoDay(d)}T${'$h'.padLeft(2, '0')}:00'],
      'temperature_2m': [for (final (_, h) in hours()) temp(h)],
      'precipitation_probability': [for (final (d, h) in hours()) falls(d, h) ? (h == 20 ? 70 : 60) : 5],
      'weather_code': [for (final (d, h) in hours()) falls(d, h) ? code : (h < 12 ? 0 : 2)],
      'is_day': [for (final (_, h) in hours()) h >= 6 && h < 18 ? 1 : 0],
    },
  };
}

CityForecast forecast(DateTime from, {Set<String> wet = const {}, int code = 73, int warmer = 0}) =>
    CityForecast.fromJson(answer(from, wet: wet, code: code, warmer: warmer), DateTime(2027, 3, 14, 8, 52));

Trip _trip({List<Map<String, Object?>>? stops, DateTime? end}) => Trip.fromJson({
  'id': 't1',
  'name': 'בודפשט עם מיכל',
  'start_date': '2027-03-13',
  'end_date': isoDay(end ?? DateTime(2027, 3, 17)),
  'destination': 'בודפשט',
  'lat': 47.4979,
  'lng': 19.0402,
  'stops': stops,
});

final _twoCities = _trip(stops: [
  {'destination': 'בודפשט', 'countryCode': 'HU', 'lat': 47.4979, 'lng': 19.0402},
  {'destination': 'וינה', 'countryCode': 'AT', 'lat': 48.2085, 'lng': 16.3721},
]);

Stay _hotel(String id, int from, int to, {int? stop}) =>
    Stay(id: id, name: id, stopIndex: stop, checkIn: DateTime(2027, 3, from), checkOut: DateTime(2027, 3, to), createdAt: DateTime(2026));

ItineraryItem _item(String id, String? start, {int? minutes, String? place, String? title, int day = 14, double sort = 1}) => ItineraryItem(
  id: id,
  day: DateTime(2027, 3, day),
  sortOrder: sort,
  kind: place == null ? 'note' : 'place',
  placeId: place,
  title: title,
  startTime: start,
  durationMinutes: minutes,
);

final _items = [
  _item('a', '10:00', minutes: 180, title: 'שופינג ברחוב ואצי'),
  _item('b', '13:30', minutes: 60, place: 'p1', sort: 2),
  _item('c', '15:30', minutes: 90, place: 'p2', sort: 3),
  _item('d', '20:00', place: 'p3', sort: 4),
  _item('e', null, title: 'לקנות מגנט', sort: 5),
  _item('f', '10:30', title: 'מוזיאון הטרור', day: 15),
  _item('g', '19:00', place: 'p3', day: 15, sort: 2),
];

class _MemoryCache extends OfflineCache {
  final files = <String, Object?>{};
  @override
  Future<Object?> read(String user, String key) async => files['$user/$key'];
  @override
  Future<void> write(String user, String key, Object? json) async => files['$user/$key'] = jsonDecode(jsonEncode(json));
}

void main() {
  late SharedPreferences prefs;

  setUpAll(() async {
    final loader = FontLoader('Rubik');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      loader.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
    }
    await loader.load();
    await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('reading a forecast', () {
    final day = forecast(DateTime(2027, 3, 13), wet: {'2027-03-14'}).on(DateTime(2027, 3, 14))!;

    test('days and hours', () {
      expect((day.max, day.min, day.sky, day.sunset, day.wind), (3, -2, Sky.snow, '17:46', 22));
      expect(day.hours, hasLength(24));
      expect(day.at(13)!.temp, 3);
      expect((day.at(12)!.night, day.at(20)!.night), (false, true));
    });

    test('snow reported at 19:00 falls from 18:00', () {
      expect((day.at(17)!.wet, day.at(18)!.wet, day.at(21)!.wet, day.at(22)!.wet), (false, true, true, false));
      expect((day.at(18)!.sky, day.at(22)!.sky), (Sky.snow, Sky.partly));
      final spell = day.spell()!;
      expect((spell.start, spell.end, spell.chance, spell.sky), (18, 22, 70, Sky.snow));
      expect(day.spell(22), isNull);
    });

    test('a day that came back empty is left out', () {
      final json = jsonDecode(jsonEncode(answer(DateTime(2027, 3, 13)))) as Map<String, dynamic>;
      ((json['daily'] as Map)['temperature_2m_max'] as List)[15] = null;
      final f = CityForecast.fromJson(json, DateTime(2027));
      expect(f.on(DateTime(2027, 3, 27)), isNotNull);
      expect(f.on(DateTime(2027, 3, 28)), isNull);
    });
  });

  group('fetching', () {
    test('an hour-old forecast is asked for again; without signal the saved one stays', () async {
      final cache = _MemoryCache();
      var now = DateTime(2027, 3, 14, 9);
      var up = true;
      final asked = <Uri>[];
      final f = Forecasts(
        cache,
        now: () => now,
        client: MockClient((r) async {
          asked.add(r.url);
          if (!up) throw const SocketException('no signal');
          return http.Response(jsonEncode(answer(DateTime(2027, 3, 14))), 200);
        }),
      );
      Future<CityForecast?> read() => f.read(47.4979, 19.0402, user: 'u1');

      expect((await read())!.fetchedAt, now);
      expect(asked.single.queryParameters, containsPair('forecast_days', '16'));
      expect(asked.single.queryParameters, containsPair('latitude', '47.50'));

      now = DateTime(2027, 3, 14, 9, 59);
      await read();
      expect(asked, hasLength(1));

      now = DateTime(2027, 3, 14, 10, 1);
      up = false;
      expect((await read())!.fetchedAt, DateTime(2027, 3, 14, 9));
      expect(asked, hasLength(2));
      up = true;
      expect((await read())!.fetchedAt, now);
    });

    test('no answer and nothing saved is no forecast', () async {
      for (final res in [http.Response('busy', 503), http.Response('{"daily": 1}', 200)]) {
        expect(await Forecasts(_MemoryCache(), client: MockClient((_) async => res)).read(1, 2, user: 'u1'), isNull);
      }
    });
  });

  group('on the trip', () {
    final one = TripWeather(trip: _trip(), stays: const [], forecasts: [forecast(DateTime(2027, 3, 13), wet: {'2027-03-14'})]);
    final data = TripData(trip: _trip(), places: places, items: _items);
    StopWeather? at(String id, int h, int m, int minutes) {
      final start = DateTime(2027, 3, 14, h, m);
      return one.during(data, _items.firstWhere((i) => i.id == id), start, start.add(Duration(minutes: minutes)));
    }

    test('a stop has the weather of its own hours', () {
      expect((at('b', 13, 30, 60)!.temp, at('b', 13, 30, 60)!.wet), (3, null));
      expect((at('d', 20, 0, 60)!.wet, at('d', 20, 0, 60)!.chance), (Sky.snow, 60));
      // Ends as the snow starts, and just after.
      expect(at('c', 16, 30, 90)!.wet, isNull);
      expect(at('c', 16, 30, 91)!.wet, Sky.snow);
      expect(one.during(data, _items[4], null, null), isNull);
    });

    test('each day follows the city of its night, and a moving day has both', () {
      final w = TripWeather(
        trip: _twoCities,
        stays: [_hotel('בודה', 13, 15, stop: 0), _hotel('וינה', 15, 17, stop: 1)],
        forecasts: [forecast(DateTime(2027, 3, 13)), forecast(DateTime(2027, 3, 13), warmer: 5)],
      );
      List<String> cities(int d) => [for (final c in w.on(DateTime(2027, 3, d))) c.city.name];
      expect(cities(13), ['בודפשט']);
      expect(cities(14), ['בודפשט']);
      expect(cities(15), ['בודפשט', 'וינה']);
      expect(cities(16), ['וינה']);
      expect(cities(17), ['וינה']);
      expect(w.day(DateTime(2027, 3, 15))!.max, 8);
      expect(w.at(DateTime(2027, 3, 15, 9))!.max, 3);
      expect(w.at(DateTime(2027, 3, 15, 13))!.max, 8);

      // A stop on the moving day takes the city it is in; a note can't tell.
      final start = DateTime(2027, 3, 15, 10);
      expect(w.during(data, _items[5], start, null), isNull);
      expect(w.during(data, _items[6], DateTime(2027, 3, 15, 19), null)!.temp, -2); // in Budapest
    });

    test('nights with no hotel stay in the last city slept in', () {
      final w = TripWeather(trip: _twoCities, stays: [_hotel('וינה', 14, 15, stop: 1)], forecasts: [forecast(DateTime(2027, 3, 13)), forecast(DateTime(2027, 3, 13))]);
      expect([for (final d in [13, 14, 16]) w.on(DateTime(2027, 3, d)).last.city.name], ['בודפשט', 'וינה', 'וינה']);
    });

    test('a forecast is only asked for when the trip is near', () async {
      Future<int> asks(DateTime now) async {
        var n = 0;
        final c = ProviderContainer(overrides: [
          tripDataProvider.overrideWith((ref, id) async => data),
          staysProvider.overrideWith((ref, id) async => []),
          weatherClockProvider.overrideWithValue(() => now),
          cityForecastProvider.overrideWith((ref, spot) async {
            n++;
            return null;
          }),
        ]);
        addTearDown(c.dispose);
        c.listen(tripWeatherProvider('t1'), (_, _) {});
        await c.read(tripDataProvider('t1').future);
        await c.pump();
        c.read(tripWeatherProvider('t1'));
        return n;
      }

      expect(await asks(DateTime(2027, 2, 20)), 0);
      expect(await asks(DateTime(2027, 2, 26)), 1);
      expect(await asks(DateTime(2027, 3, 17)), 1);
      expect(await asks(DateTime(2027, 3, 20)), 0);
    });

    test('the minus stays in front in Hebrew', () => expect(degrees(-2), '\u200E−2°\u200E'));
  });

  group('screens', () {
    Widget app(Widget home, DateTime now, {Trip? trip, List<Stay> stays = const [], List<ItineraryItem>? items, bool offline = false, Locale locale = const Locale('he'), CoverPhoto? cover}) => ProviderScope(
      overrides: [
        supabaseProvider.overrideWithValue(SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false))),
        prefsProvider.overrideWithValue(prefs),
        tripDataProvider.overrideWith((ref, id) async => TripData(trip: trip ?? _trip(), places: places, items: items ?? _items)),
        staysProvider.overrideWith((ref, id) async => stays),
        documentsProvider.overrideWith((ref, id) async => []),
        expensesProvider.overrideWith((ref, id) async => []),
        membersProvider.overrideWith((ref, id) async => const [Member(userId: 'u1', displayName: 'דנה'), Member(userId: 'u2', displayName: 'נועה')]),
        checklistProvider.overrideWith((ref, id) async => const Checklist(items: [], checks: [])),
        coverPhotoProvider.overrideWith((ref, id) async => cover),
        meProvider.overrideWithValue('u1'),
        weatherClockProvider.overrideWithValue(() => now),
        cityForecastProvider.overrideWith((ref, spot) async => offline
            ? null
            : spot.lng < 17
            ? forecast(now, wet: {'2027-03-15'}, code: 63, warmer: 5)
            : forecast(now, wet: {'2027-03-14', '2027-03-15'})),
      ],
      child: MaterialApp(
        theme: buildTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ),
    );

    void phone(WidgetTester tester, [double width = 390, double height = 1000]) {
      tester.view.physicalSize = Size(width * 2, height * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
    }

    testWidgets('הטיול on a trip morning', (tester) async {
      phone(tester);
      final now = DateTime(2027, 3, 14, 9);
      await tester.pumpWidget(app(HomeScreen(tripId: 't1', now: now), now));
      await tester.pumpAndSettle();
      expect(find.text('שלג מ־18:00'), findsOneWidget);
      expect(find.text('שלג בזמן הביקור, סיכוי 60%'), findsOneWidget);
      await expectLater(find.byType(HomeScreen), matchesGoldenFile('goldens/weather_home.png'));

      await tester.tap(find.byType(WeatherChip));
      await tester.pumpAndSettle();
      expect(find.byType(WeatherSheet), findsOneWidget);
      expect(find.text('שקיעה 17:46'), findsOneWidget);
    });

    testWidgets('הטיול in the evening shows tomorrow', (tester) async {
      phone(tester);
      final now = DateTime(2027, 3, 14, 22, 30);
      await tester.pumpWidget(app(HomeScreen(tripId: 't1', now: now), now));
      await tester.pumpAndSettle();
      expect(find.byType(DayWeatherBar), findsOneWidget);
      await expectLater(find.byType(HomeScreen), matchesGoldenFile('goldens/weather_evening.png'));
    });

    testWidgets('before the trip: the days in reach, and when the next one arrives', (tester) async {
      phone(tester);
      final now = DateTime(2027, 3, 1);
      await tester.pumpWidget(app(HomeScreen(tripId: 't1', now: now), now));
      await tester.pumpAndSettle();
      expect(find.text('מה מזג האוויר יהיה'), findsOneWidget);
      expect(find.text('התחזית תגיע מחר'), findsOneWidget); // 17.3
      expect(find.textContaining('זו הערכה'), findsOneWidget);
      await expectLater(find.byType(HomeScreen), matchesGoldenFile('goldens/weather_before.png'));
    });

    testWidgets('לו״ז: every day, every stop, and the hours', (tester) async {
      phone(tester);
      final now = DateTime(2027, 3, 14, 9);
      await tester.pumpWidget(app(TodayScreen(tripId: 't1', now: now), now));
      await tester.pumpAndSettle();
      expect(find.byType(DayWeatherBar), findsOneWidget);
      await expectLater(find.byType(TodayScreen), matchesGoldenFile('goldens/weather_plan.png'));

      // The day is longer than the screen: in a taller one every stop is built.
      final size = tester.view.physicalSize;
      tester.view.physicalSize = Size(size.width, size.height * 2);
      await tester.pumpAndSettle();
      expect(find.byType(StopTemp), findsNWidgets(4));
      expect(find.text('שלג בזמן הביקור, סיכוי 60%'), findsOneWidget);
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DayWeatherBar));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/weather_sheet.png'));
    });

    testWidgets('a day between two cities', (tester) async {
      phone(tester);
      final now = DateTime(2027, 3, 10);
      await tester.pumpWidget(app(
        TodayScreen(tripId: 't1', now: now),
        now,
        trip: _twoCities,
        stays: [_hotel('בודה', 13, 15, stop: 0), _hotel('וינה', 15, 17, stop: 1)],
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      expect(find.text('בבוקר'), findsOneWidget);
      expect(find.text('מהצהריים'), findsOneWidget);
      await expectLater(find.byType(TodayScreen), matchesGoldenFile('goldens/weather_cities.png'));
    });

    testWidgets('without a forecast the screens look as before', (tester) async {
      phone(tester);
      final now = DateTime(2027, 3, 14, 9);
      for (final screen in [HomeScreen(tripId: 't1', now: now), TodayScreen(tripId: 't1', now: now)]) {
        await tester.pumpWidget(app(screen, now, offline: true));
        await tester.pumpAndSettle();
        expect(find.byType(SkyIcon), findsNothing);
        expect(find.byType(WeatherChip), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('in English', (tester) async {
      phone(tester);
      final now = DateTime(2027, 3, 14, 9);
      await tester.pumpWidget(app(HomeScreen(tripId: 't1', now: now), now, locale: const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.text('Snow from 18:00'), findsOneWidget);
      expect(find.text('Snow during your visit, 60% chance'), findsOneWidget);
    });

    testWidgets('overlapping stops stand side by side in the hours', (tester) async {
      phone(tester);
      final now = DateTime(2027, 3, 14, 9);
      await tester.pumpWidget(app(
        Scaffold(body: WeatherSheet(tripId: 't1', day: DateTime(2027, 3, 14))),
        now,
        items: [_item('x', '10:00', minutes: 180, title: 'אחת'), _item('y', '11:00', minutes: 60, title: 'שתיים', sort: 2), _item('z', '23:30', minutes: 120, title: 'לילה', sort: 3)],
      ));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('אחת')).overlaps(tester.getRect(find.text('שתיים'))), isFalse);
      expect(find.text('לילה'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    // The day used to climb over the trip's name: a long title, squeezed by the faces, the weather
    // and the photo's credit, in a photo of one height.
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('nothing covers the trip name on הטיול, in $locale', (tester) async {
        const cover = CoverPhoto(id: 'c', url: 'http://localhost/c.jpg', author: 'Jure Tufekcic', authorUrl: 'http://localhost/a', link: 'http://localhost/p');
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        for (final (width, scale) in [(393.0, 1.0), (340.0, 1.3)]) {
          phone(tester, width, 852);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          // Before, a morning, a free midday, an evening, after.
          for (final now in [DateTime(2027, 3, 5, 9), DateTime(2027, 3, 14, 9), DateTime(2027, 3, 17, 12), DateTime(2027, 3, 17, 22), DateTime(2027, 3, 20, 9)]) {
            await tester.pumpWidget(app(HomeScreen(tripId: 't1', now: now), now, locale: locale, cover: cover));
            await tester.pumpAndSettle();
            final reason = '$locale at $now, $width wide, text x$scale';
            expect(tester.takeException(), isNull, reason: reason);
            final hero = tester.widget<HomeHero>(find.byType(HomeHero));
            final title = tester.getRect(find.text(hero.title));
            expect(title.top, greaterThan(tester.getRect(find.byType(TripNameButton)).bottom), reason: reason);
            if (scale == 1) expect(title.height, lessThan(45), reason: '$reason: one line');
            final subtitle = tester.getRect(find.text(hero.subtitle));
            expect(subtitle.top, greaterThanOrEqualTo(title.bottom), reason: reason);
            expect(subtitle.bottom, lessThanOrEqualTo(tester.getRect(find.byType(HomeHero)).bottom), reason: reason);
            expect(find.byType(TravelersRow), findsOneWidget);
            expect(find.descendant(of: find.byType(CoverFooter), matching: find.text('Jure Tufekcic')), findsOneWidget);
            if (scale == 1 && locale.languageCode == 'en' && now.day == 17 && now.hour == 12) {
              await expectLater(find.byType(HomeScreen), matchesGoldenFile('goldens/home_free_day_en.png'));
            }
            await tester.pumpWidget(const SizedBox());
          }
        }
      });
    }

    testWidgets('large text on a narrow phone does not overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      phone(tester, 340, 700);
      for (final (now, screen) in [
        for (final now in [DateTime(2027, 3, 1), DateTime(2027, 3, 14, 9), DateTime(2027, 3, 14, 22, 30)]) (now, HomeScreen(tripId: 't1', now: now)),
        (DateTime(2027, 3, 14, 9), TodayScreen(tripId: 't1', now: DateTime(2027, 3, 14, 9))),
        (DateTime(2027, 3, 14, 9), Scaffold(body: WeatherSheet(tripId: 't1', day: DateTime(2027, 3, 14)))),
      ]) {
        await tester.pumpWidget(app(screen, now));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$screen at $now');
        await tester.pumpWidget(const SizedBox());
      }
    });
  });
}
