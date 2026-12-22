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
import 'package:trips/src/data/legs.dart';
import 'package:trips/src/data/live_sync.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/offline_cache.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/stays.dart';
import 'package:trips/src/data/web_api.dart';
import 'package:trips/src/data/trip_actions.dart';
import 'package:trips/src/home/home_screen.dart';
import 'package:trips/src/home/late.dart';
import 'package:trips/src/home/trip_day.dart';
import 'package:trips/src/notifications/countdown_service.dart';
import 'package:trips/src/router.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/trips/trips_screen.dart';

import 'helpers.dart';

final _day = DateTime(2027, 3, 14);

class _Actions extends TripActions {
  _Actions() : super(SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false)));

  final saved = <List<StopChange>>[];
  bool fail = false;

  @override
  Future<void> retimeStops(List<StopChange> changes) async {
    if (fail) throw Exception('offline');
    saved.add(changes);
  }
}

ItineraryItem _item(String id, {String? start, int? minutes, String? title, String? place, DateTime? day, double sort = 1}) => ItineraryItem(
  id: id,
  day: day ?? _day,
  sortOrder: sort,
  kind: place == null ? 'note' : 'place',
  placeId: place,
  title: title,
  startTime: start,
  durationMinutes: minutes,
);

final _data = TripData(
  trip: trip,
  places: places,
  items: [
    _item('a', start: '10:00', minutes: 180, title: 'שופינג ברחוב ואצי'),
    _item('b', start: '13:30', minutes: 60, place: 'p1', sort: 2),
    _item('c', start: '15:30', minutes: 90, place: 'p2', sort: 3),
    _item('d', start: '20:00', place: 'p3', sort: 4),
    _item('e', title: 'לקנות מגנט', sort: 5),
    _item('f', start: '10:30', title: 'מוזיאון הטרור', day: DateTime(2027, 3, 15)),
  ],
);

final _hotel = Stay(
  id: 's1',
  name: 'Museum Hotel',
  address: 'Trefort u. 2',
  phone: '+36 1 485 1080',
  lat: 47.4925,
  lng: 19.0627,
  checkIn: DateTime(2027, 3, 13),
  checkOut: DateTime(2027, 3, 16),
  createdAt: DateTime(2026, 12, 1),
);

final _docs = [
  TripDocument(id: 'd1', kind: DocumentKind.ticket, title: 'כרטיסים לסצ׳ני', storagePath: 't1/d1.pdf', createdAt: DateTime(2026), itineraryItemId: 'c'),
  TripDocument(id: 'd2', kind: DocumentKind.passport, title: 'דרכון', storagePath: 't1/d2.jpg', createdAt: DateTime(2026), isSensitive: true),
  TripDocument(id: 'd3', kind: DocumentKind.flight, title: 'טיסה הלוך', storagePath: 't1/d3.pdf', createdAt: DateTime(2026), relevantOn: DateTime(2027, 3, 13)),
];

Expense _expense(String id, double amount, String by, {String currency = 'HUF', double rate = 0.01}) => Expense(
  id: id,
  amount: amount,
  currency: currency,
  rateToHome: rate,
  category: ExpenseCategory.food,
  paidBy: by,
  spentOn: _day,
  isShared: true,
  createdAt: _day,
);

final _checklist = Checklist(
  items: const [
    ChecklistItem(id: 'c1', kind: ChecklistKind.task, section: ChecklistSection.documents, title: 'דרכונים בתוקף', dueDaysBefore: 60),
    ChecklistItem(id: 'c2', kind: ChecklistKind.task, section: ChecklistSection.money, title: 'להחליף כסף לפורינט', dueDaysBefore: 7, assignee: 'u2'),
  ],
  checks: const [ChecklistCheck(itemId: 'c1', userId: 'u1')],
);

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

  group('the clock', () {
    ({TripPhase phase, DateTime day}) at(DateTime now, [TripData? data]) => tripMoment(data ?? _data, now);

    test('before, during and after follow the dates', () {
      expect(at(DateTime(2027, 3, 12, 23, 59)).phase, TripPhase.before);
      expect(at(DateTime(2027, 3, 13)), (phase: TripPhase.during, day: DateTime(2027, 3, 13)));
      expect(at(DateTime(2027, 3, 17, 23)).phase, TripPhase.during);
      expect(at(DateTime(2027, 3, 18, 4)).phase, TripPhase.after);
    });

    test('a late night belongs to the day before, unless the new day starts early', () {
      expect(at(DateTime(2027, 3, 15, 2)).day, _day);
      expect(at(DateTime(2027, 3, 15, 4)).day, DateTime(2027, 3, 15));
      expect(at(DateTime(2027, 3, 18, 2)), (phase: TripPhase.during, day: DateTime(2027, 3, 17)));
      final early = TripData(trip: trip, places: const [], items: [_item('x', start: '06:10', title: 'טיסה', day: DateTime(2027, 3, 15))]);
      expect(at(DateTime(2027, 3, 15, 2), early).day, DateTime(2027, 3, 15));
    });

    test('now, next and what follows', () {
      final plan = planDay(_data, _day, DateTime(2027, 3, 14, 11, 20));
      expect(plan.current?.item.id, 'a');
      expect([for (final s in plan.queue) s.item.id], ['b', 'c', 'd', 'e']);

      final between = planDay(_data, _day, DateTime(2027, 3, 14, 13, 10));
      expect(between.current, isNull);
      expect(between.previous?.item.id, 'a');
      expect(between.next?.item.id, 'b');
    });

    test('a stop marked done early moves on to the next one', () {
      final plan = planDay(_data, _day, DateTime(2027, 3, 14, 11, 20), done: {'a'});
      expect(plan.current, isNull);
      expect(plan.next?.item.id, 'b');
    });

    test('without a duration a stop lasts an hour, or until the next one', () {
      final data = TripData(trip: trip, places: const [], items: [_item('x', start: '10:00', title: 'x'), _item('y', start: '10:30', title: 'y', sort: 2)]);
      expect(planDay(data, _day, DateTime(2027, 3, 14, 10, 20)).current?.end, DateTime(2027, 3, 14, 10, 30));
      expect(planDay(data, _day, DateTime(2027, 3, 14, 11, 20)).current?.item.id, 'y');
      expect(planDay(data, _day, DateTime(2027, 3, 14, 11, 30)).isOver, isTrue);
    });

    test('the day ends late in the evening even with an any-time stop open', () {
      expect(planDay(_data, _day, DateTime(2027, 3, 14, 21, 30)).next?.item.id, 'e');
      expect(planDay(_data, _day, DateTime(2027, 3, 14, 22)).isOver, isTrue);
      expect(planDay(_data, _day, DateTime(2027, 3, 15, 1)).isOver, isTrue);
    });

    test('documents: linked and dated ones on their day, passports on the first', () {
      List<String> on(int d) => [for (final x in documentsFor(_data, _docs, [_hotel], DateTime(2027, 3, d))) x.id];
      expect(on(13), ['d2', 'd3']);
      expect(on(14), ['d1']);
      expect(on(15), isEmpty);
    });
  });

  test('a walk leaves its length before the start, rounded up', () {
    final leg = RouteLeg.fromJson({'mode': 'walk', 'durationSec': 481, 'departure': null, 'sections': []});
    expect(leg.leaveBy(DateTime(2027, 3, 14, 13, 30)), DateTime(2027, 3, 14, 13, 21));
  });

  test('the route call: what is sent, a kept answer without signal, and nothing without either', () async {
    var online = true;
    final urls = <Uri>[];
    final dir = await Directory.systemTemp.createTemp('legs');
    addTearDown(() => dir.delete(recursive: true));
    ProviderContainer container() {
      final c = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          offlineCacheProvider.overrideWithValue(OfflineCache(root: () async => dir)),
          webApiProvider.overrideWithValue(
            WebApi(
              () async => 'token',
              baseUrl: 'https://example.com',
              client: MockClient((req) async {
                urls.add(req.url);
                if (!online) throw const SocketException('offline');
                return http.Response('{"leg":{"mode":"walk","durationSec":480,"sections":[]}}', 200);
              }),
            ),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    const q = (tripId: 't1', fromLat: 47.5, fromLng: 19.0, toLat: 47.51, toLng: 19.01, mode: TravelMode.walk, arrive: null);
    expect((await container().read(legProvider(q).future))?.minutes, 8);
    expect(urls.single.path, '/api/trips/t1/route');
    expect(urls.single.queryParameters, {'from': '47.500000,19.000000', 'to': '47.510000,19.010000', 'mode': 'walk'});

    online = false;
    expect((await container().read(legProvider(q).future))?.minutes, 8);
    const other = (tripId: 't1', fromLat: 47.6, fromLng: 19.0, toLat: 47.51, toLng: 19.01, mode: TravelMode.walk, arrive: null);
    expect(await container().read(legProvider(other).future), isNull);
  });

  group('running late', () {
    DelayPlan late(DateTime now, int minutes, {List<TripDocument>? docs, TripData? data}) =>
        DelayPlan(data ?? _data, planDay(data ?? _data, _day, now), _day, Duration(minutes: minutes), docs ?? _docs);
    final now = DateTime(2027, 3, 14, 12, 50);

    test('stays longer, moves up to the booked stop, and leaves the rest', () {
      final l = late(now, 30);
      expect(l.shift, hasLength(2));
      expect(l.shift[0].id, 'a');
      expect(l.shift[0].to, {'duration_minutes': 210});
      expect(l.shift[1].id, 'b');
      expect(l.shift[1].to, {'start_time': '14:00'});
      expect(l.shift[1].from, {'start_time': '13:30'});
      expect(l.booked?.item.id, 'c');
      expect([for (final s in l.rest) s.item.id], ['d']);
      expect(l.possible, isTrue);
    });

    test('without tickets the whole day moves, but not past midnight', () {
      expect([for (final c in late(now, 30, docs: []).shift) c.id], ['a', 'b', 'c', 'd']);
      final night = TripData(trip: trip, places: places, items: [_item('x', start: '20:00', minutes: 60, title: 'x'), _item('y', start: '23:30', title: 'y')]);
      expect(late(DateTime(2027, 3, 14, 20, 10), 15, data: night).possible, isTrue);
      final l = late(DateTime(2027, 3, 14, 20, 10), 30, data: night);
      expect((l.pastMidnight, l.possible), (true, false));
    });

    test('warns when it gets tight, and never moves a stop past the booked one', () {
      TripData at(String start) => TripData(
        trip: trip,
        places: places,
        items: [_item('a', start: '10:00', minutes: 180, title: 'a'), _item('b', start: '13:30', minutes: 60, title: 'b'), _item('c', start: start, title: 'c')],
      );
      expect(late(now, 15, data: at('15:30')).tight, isFalse);
      final tight = late(now, 60, data: at('15:00'));
      expect((tight.tight, tight.missed, tight.possible, tight.room), (true, false, true, const Duration(minutes: 30)));
      final gone = late(now, 60, data: at('14:30'));
      expect((gone.missed, gone.possible), (true, false));
    });

    test('a flight needs no document to keep its time', () {
      final flight = ItineraryItem(id: 'f', day: _day, sortOrder: 1, kind: 'flight', title: 'f', startTime: '18:00');
      expect(isBooked(flight, const []), isTrue);
    });

    test('a failed save puts back what already changed', () async {
      final sent = <String>[];
      final db = SupabaseClient(
        'http://localhost',
        'test',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((req) async {
          sent.add('${req.url.queryParameters['id']} ${req.body}');
          return http.Response('', sent.length == 2 ? 400 : 204, request: req);
        }),
      );
      await expectLater(TripActions(db).retimeStops(late(now, 30).shift), throwsA(anything));
      expect(sent, [
        'eq.a {"duration_minutes":210}',
        'eq.b {"start_time":"14:00"}',
        'eq.a {"duration_minutes":180}',
        'eq.b {"start_time":"13:30"}',
      ]);
    });
  });

  group('הטיול', () {
    LegQuery? asked;
    var actions = _Actions();
    setUp(() => actions = _Actions());
    RouteLeg? route;
    setUp(() => (asked, route) = (null, null));

    Widget app(DateTime now, {TripData? data, Locale locale = const Locale('he')}) => ProviderScope(
      overrides: [
        supabaseProvider.overrideWithValue(SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false))),
        prefsProvider.overrideWithValue(prefs),
        tripDataProvider.overrideWith((ref, id) async => data ?? _data),
        staysProvider.overrideWith((ref, id) async => [_hotel]),
        documentsProvider.overrideWith((ref, id) async => _docs),
        expensesProvider.overrideWith((ref, id) async => [_expense('e1', 12400, 'u1'), _expense('e2', 6000, 'u2')]),
        membersProvider.overrideWith((ref, id) async => const [Member(userId: 'u1', displayName: 'דנה'), Member(userId: 'u2', displayName: 'נועה')]),
        checklistProvider.overrideWith((ref, id) async => _checklist),
        coverPhotoProvider.overrideWith((ref, id) async => null),
        meProvider.overrideWithValue('u1'),
        tripActionsProvider.overrideWithValue(actions),
        legProvider.overrideWith((ref, q) async {
          asked = q;
          return route;
        }),
      ],
      child: MaterialApp(
        theme: buildTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: HomeScreen(tripId: 't1', now: now),
      ),
    );

    Future<void> show(WidgetTester tester, DateTime now, {TripData? data, Locale locale = const Locale('he')}) async {
      tester.view.physicalSize = const Size(390 * 2, 900 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(now, data: data, locale: locale));
      await tester.pumpAndSettle();
    }

    testWidgets('before the trip: the next task and what is missing', (tester) async {
      await show(tester, DateTime(2027, 3, 1));
      expect(find.text('עוד 12 ימים'), findsOneWidget);
      expect(find.text('להחליף כסף לפורינט'), findsOneWidget);
      expect(find.text('המשימה הבאה · עד 6.3 · נועה'), findsOneWidget);
      expect(find.text('לילה אחד בלי לינה'), findsOneWidget); // 16.3
      expect(find.text('3 ימים עוד ריקים'), findsOneWidget);
      await expectLater(find.byType(HomeScreen), matchesGoldenFile('goldens/home_before.png'));
    });

    testWidgets('during a stop: time left, the next one, documents and spending', (tester) async {
      await show(tester, DateTime(2027, 3, 14, 11, 20));
      expect(find.text('עכשיו · עד 13:00'), findsOneWidget);
      expect(find.text('עוד 1:40 שע׳'), findsOneWidget);
      expect(find.text('הבא בתור · 13:30'), findsOneWidget);
      expect(find.text('כרטיסים לסצ׳ני'), findsOneWidget);
      expect(find.text('Museum Hotel'), findsOneWidget);
      await expectLater(find.byType(HomeScreen), matchesGoldenFile('goldens/home_now.png'));
    });

    testWidgets('"סיימנו" moves on, is kept on the phone, and can be undone', (tester) async {
      await show(tester, DateTime(2027, 3, 14, 11, 20));
      await tester.tap(find.text('סיימנו'));
      await tester.pumpAndSettle();
      expect(find.text('עכשיו · עד 13:00'), findsNothing);
      expect(find.text('בעוד 2:10 שע׳'), findsOneWidget);
      expect(prefs.getStringList('done-stops'), ['2027-03-14|a']);

      await tester.tap(find.text('ביטול'));
      await tester.pumpAndSettle();
      expect(find.text('עכשיו · עד 13:00'), findsOneWidget);
      expect(prefs.getStringList('done-stops'), isEmpty);
    });

    testWidgets('leave-by: from the hotel when only a note came before, by transit when it is far', (tester) async {
      route = RouteLeg.fromJson({
        'mode': 'transit',
        'durationSec': 1090,
        'departure': isoWithOffset(DateTime(2027, 3, 14, 13, 4)),
        'sections': [
          {'line': null},
          {'line': {'name': '16'}},
        ],
        'attributions': [
          {'text': 'BKK', 'href': 'https://bkk.hu'},
        ],
      });
      await show(tester, DateTime(2027, 3, 14, 11, 20));
      expect(asked?.fromLat, _hotel.lat);
      expect(asked?.mode, TravelMode.transit);
      expect(asked?.arrive, startsWith('2027-03-14T13:30:00'));
      expect(find.text('לצאת ב־13:04 · קו 16 · 19 דק׳'), findsOneWidget);
      expect(find.text('BKK'), findsOneWidget);
      await expectLater(find.byType(HomeScreen), matchesGoldenFile('goldens/home_leave.png'));

      // Between stops it moves to the big card's pill, and then says it is time.
      await show(tester, DateTime(2027, 3, 14, 13, 2));
      expect(find.text('לצאת ב־13:04'), findsOneWidget);
      await show(tester, DateTime(2027, 3, 14, 13, 10));
      expect(find.text('זמן לצאת'), findsOneWidget);
    });

    testWidgets('without a route it falls back to the estimate', (tester) async {
      await show(tester, DateTime(2027, 3, 14, 13, 10));
      expect(find.text('בעוד 20 דק׳'), findsOneWidget);
      expect(find.textContaining('כ־'), findsOneWidget);
    });

    testWidgets('running late: shows what moves, saves it, and can be undone', (tester) async {
      await show(tester, DateTime(2027, 3, 14, 12, 50));
      await tester.tap(find.text('מתעכבים'));
      await tester.pumpAndSettle();
      expect(find.text('היה 13:30'), findsOneWidget);
      expect(find.text('14:00'), findsOneWidget);
      expect(find.text('יש כרטיס או מסמך, נשאר בשעה שלו'), findsOneWidget);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/home_late.png'));
      await tester.tap(find.text('15 דק׳'));
      await tester.pumpAndSettle();
      expect(find.text('13:45'), findsOneWidget);
      await tester.tap(find.text('הזזה ב־15 דק׳'));
      await tester.pumpAndSettle();
      expect(actions.saved.single.last.to, {'start_time': '13:45'});
      expect(find.text('היום זז ב־15 דק׳'), findsOneWidget);
      await tester.tap(find.text('ביטול'));
      await tester.pumpAndSettle();
      expect(actions.saved.last.last.to, {'start_time': '13:30'});
    });

    testWidgets('running late: skipping takes the time off the next stop, and a failed save says so', (tester) async {
      await show(tester, DateTime(2027, 3, 14, 12, 50));
      await tester.tap(find.text('מתעכבים'));
      await tester.pumpAndSettle();
      actions.fail = true;
      await tester.tap(find.textContaining('לדלג על'));
      await tester.pumpAndSettle();
      expect(find.textContaining('לא נשמר'), findsOneWidget);
      actions.fail = false;
      await tester.tap(find.textContaining('לדלג על'));
      await tester.pumpAndSettle();
      expect(actions.saved.single.last.to, {'start_time': null});
      expect(find.textContaining('דילגנו על'), findsOneWidget);
    });

    testWidgets('tapping a note opens it for editing', (tester) async {
      await show(tester, DateTime(2027, 3, 14, 11, 20));
      await tester.tap(find.text('לקנות מגנט'));
      await tester.pumpAndSettle();
      expect(find.text('עריכת הערה'), findsOneWidget);
    });

    testWidgets('in the morning: the first stop', (tester) async {
      await show(tester, DateTime(2027, 3, 14, 8, 40));
      expect(find.text('בוקר טוב!'), findsOneWidget);
      expect(find.text('התחנה הראשונה · 10:00'), findsOneWidget);
      await expectLater(find.byType(HomeScreen), matchesGoldenFile('goldens/home_morning.png'));
    });

    testWidgets('in the evening: back to the hotel, and tomorrow', (tester) async {
      await show(tester, DateTime(2027, 3, 14, 22, 30));
      expect(find.text('ערב טוב'), findsOneWidget);
      expect(find.text('חזרה למלון'), findsOneWidget);
      expect(find.text('התקשרות'), findsOneWidget);
      expect(find.text('מחר, יום שני'), findsOneWidget);
      expect(find.text('מוזיאון הטרור'), findsOneWidget);
      expect(find.text('מסמכים להיום'), findsNothing);
      await expectLater(find.byType(HomeScreen), matchesGoldenFile('goldens/home_evening.png'));
    });

    testWidgets('a day with nothing planned points to the pool', (tester) async {
      await show(tester, DateTime(2027, 3, 16, 12));
      expect(find.text('היום פנוי'), findsOneWidget);
      expect(find.text('מקום אחד מחכה במאגר'), findsOneWidget);
      expect(find.text('אין לינה'), findsOneWidget);
    });

    testWidgets('after the trip: the recap and who owes whom', (tester) async {
      await show(tester, DateTime(2027, 3, 20));
      expect(find.text('איזה טיול!'), findsOneWidget);
      expect(find.text('נועה מעביר/ה ל־דנה'), findsOneWidget);
      expect(find.text('מקום אחד נשאר במאגר, לפעם הבאה'), findsOneWidget);
      await expectLater(find.byType(HomeScreen), matchesGoldenFile('goldens/home_after.png'));
    });

    testWidgets('in English', (tester) async {
      await show(tester, DateTime(2027, 3, 14, 11, 20), locale: const Locale('en'));
      expect(find.text('Now · until 13:00'), findsOneWidget);
      expect(find.text('1:40 h left'), findsOneWidget);
    });

    testWidgets('large text on a narrow phone does not overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(340 * 2, 700 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      for (final now in [DateTime(2027, 3, 1), DateTime(2027, 3, 14, 11, 20), DateTime(2027, 3, 14, 22, 30), DateTime(2027, 3, 20)]) {
        await tester.pumpWidget(app(now));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('opening the app', () {
    Future<String> open(WidgetTester tester, Trip t) async {
      final router = buildRouter(signedIn: () => true);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          supabaseProvider.overrideWithValue(SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false))),
          prefsProvider.overrideWithValue(prefs),
          tripsProvider.overrideWith((ref) async => [t]),
          deletedTripsProvider.overrideWith((ref) async => []),
          tripDataProvider.overrideWith((ref, id) async => TripData(trip: t, places: const [], items: const [])),
          tripLiveProvider.overrideWith((ref, id) {}),
          staysProvider.overrideWith((ref, id) async => []),
          documentsProvider.overrideWith((ref, id) async => []),
          expensesProvider.overrideWith((ref, id) async => []),
          membersProvider.overrideWith((ref, id) async => []),
          checklistProvider.overrideWith((ref, id) async => _checklist),
          coverPhotoProvider.overrideWith((ref, id) async => null),
        ],
        child: MaterialApp.router(
          theme: buildTheme(),
          locale: const Locale('he'),
          supportedLocales: const [Locale('he')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ));
      await tester.pumpAndSettle();
      final first = router.routerDelegate.currentConfiguration.uri.path;
      // Going back to the list stays there.
      router.go('/');
      await tester.pumpAndSettle();
      expect(find.byType(TripsScreen), findsOneWidget);
      return first;
    }

    Trip around(int from, int to) {
      final n = DateTime.now();
      return Trip(id: 't9', name: 'טיול', startDate: DateTime(n.year, n.month, n.day + from), endDate: DateTime(n.year, n.month, n.day + to));
    }

    testWidgets('during a trip it goes straight to it, once', (tester) async => expect(await open(tester, around(-1, 1)), '/t/t9/home'));
    testWidgets('before a trip it stays on the list', (tester) async => expect(await open(tester, around(3, 5)), '/'));
  });
}
