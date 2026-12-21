import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/documents.dart';
import 'package:trips/src/data/expenses.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/offline_cache.dart';
import 'package:trips/src/data/outbox.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/stays.dart';
import 'package:trips/src/expenses/expenses_screen.dart';
import 'package:trips/src/stays/stay_sheet.dart';
import 'package:trips/src/stays/stays_screen.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/timeline/timeline_screen.dart';

import 'helpers.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('Rubik');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
  }
  await loader.load();
  await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

final _trip = Trip(
  id: 't1',
  name: 'וינה ובודפשט',
  startDate: DateTime(2027, 3, 13),
  endDate: DateTime(2027, 3, 18),
  destination: 'וינה, בודפשט',
  localCurrency: 'EUR',
  homeCurrency: 'ILS',
  stops: const ['וינה', 'בודפשט'],
);
final _data = TripData(trip: _trip, places: places, items: items);

Stay _stay(String id, String name, int inDay, int outDay, {int? stop, String kind = 'hotel', double? price, StayPayment? payment}) =>
    Stay(
      id: id,
      kind: kind,
      name: name,
      stopIndex: stop,
      checkIn: DateTime(2027, 3, inDay),
      checkOut: DateTime(2027, 3, outDay),
      createdAt: DateTime(2027, 1, 1),
      price: price,
      currency: price == null ? null : 'EUR',
      payment: payment,
    );

final _stays = [
  Stay(
    id: 's1',
    name: 'Hotel Motel One Wien',
    stopIndex: 0,
    checkIn: DateTime(2027, 3, 13),
    checkOut: DateTime(2027, 3, 15),
    checkInTime: '15:00',
    checkOutTime: '11:00',
    address: 'Ausstellungsstraße 40, Wien',
    lat: 48.2167,
    lng: 16.3954,
    confirmation: '4821.993.120',
    provider: 'Booking.com',
    price: 312,
    currency: 'EUR',
    payment: StayPayment.paid,
    freeCancelUntil: DateTime(2027, 3, 6),
    createdAt: DateTime(2027, 1, 1),
  ),
  _stay('s2', 'לילה בדרך', 15, 16, kind: 'transit'),
  _stay('s3', 'Aria Hotel Budapest', 16, 18, stop: 1, price: 540, payment: StayPayment.atProperty),
];

final _expenses = [
  Expense(
    id: 'e1',
    amount: 312,
    currency: 'EUR',
    rateToHome: 3.95,
    category: ExpenseCategory.lodging,
    paidBy: 'u1',
    spentOn: DateTime(2027, 3, 13),
    isShared: true,
    createdAt: DateTime(2027, 1, 2),
    description: 'Hotel Motel One Wien · 2 לילות',
    stayId: 's1',
  ),
];

final _docs = [
  TripDocument(
    id: 'd1',
    kind: DocumentKind.lodging,
    title: 'אישור הזמנה · Motel One',
    storagePath: 't1/d1.pdf',
    createdAt: DateTime(2027, 1, 3),
    stayId: 's1',
  ),
];

Widget _app(Widget child, {List<Stay>? stays, List<Expense>? expenses}) => ProviderScope(
  overrides: [
    supabaseProvider.overrideWithValue(SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false))),
    tripDataProvider.overrideWith((ref, id) async => _data),
    staysProvider.overrideWith((ref, id) async => stays ?? _stays),
    expensesProvider.overrideWith((ref, id) async => expenses ?? _expenses),
    documentsProvider.overrideWith((ref, id) async => _docs),
    membersProvider.overrideWith((ref, id) async => const [Member(userId: 'u1', displayName: 'שחר'), Member(userId: 'u2', displayName: 'מיכל')]),
    meProvider.overrideWithValue('u1'),
  ],
  child: MaterialApp(
    theme: buildTheme(),
    locale: const Locale('he'),
    supportedLocales: const [Locale('he')],
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: child,
  ),
);

void main() {
  setUpAll(_loadFonts);

  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  group('stays', () {
    test('reads a row and counts its nights', () {
      final s = Stay.fromJson({
        'id': 's',
        'kind': 'hotel',
        'name': 'Aria',
        'stop_index': 1,
        'check_in': '2027-03-30',
        'check_out': '2027-04-02',
        'check_in_time': '15:00:00',
        'price': '540.00',
        'currency': 'EUR',
        'payment': 'at_property',
        'created_at': '2027-01-01T10:00:00Z',
      });
      expect(s.nights, 3);
      expect(s.checkInTime, '15:00');
      expect(s.price, 540);
      expect(s.payment, StayPayment.atProperty);
      expect(s.coversNight(DateTime(2027, 4, 1)), isTrue);
      expect(s.coversNight(DateTime(2027, 4, 2)), isFalse);
    });

    test('covers each night but the last day, and finds gaps and doubles', () {
      final cover = nightCoverage(_trip, [..._stays, _stay('x', 'כפול', 13, 14, stop: 0)]);
      expect(cover.length, 5);
      expect(cover.map((c) => c.stays.length), [2, 1, 1, 1, 1]);
      final gap = nightCoverage(_trip, [_stays[0]]);
      expect(gap.where((c) => c.stays.isEmpty).map((c) => c.night.day), [15, 16, 17]);
    });

    test('form input becomes a row with price and currency together', () {
      final row = StayInput(name: ' Aria ', checkIn: DateTime(2027, 3, 16), checkOut: DateTime(2027, 3, 18), price: 540, notes: '  ').toRow();
      expect(row['name'], 'Aria');
      expect(row['check_in'], '2027-03-16');
      expect(row['price'], isNull, reason: 'no currency, so no price');
      expect(row['notes'], isNull);
      final paid = StayInput.of(_stays[2], payment: StayPayment.paid).toRow();
      expect(paid['payment'], 'paid');
      expect(paid['price'], 540);
      expect(paid['currency'], 'EUR');
    });

    test('trips read their cities', () {
      final t = Trip.fromJson({
        'id': 't',
        'name': 'n',
        'start_date': '2027-03-13',
        'end_date': '2027-03-18',
        'stops': [
          {'destination': 'וינה', 'countryCode': 'AT'},
          {'destination': 'בודפשט', 'countryCode': 'HU'},
        ],
      });
      expect(t.stops, ['וינה', 'בודפשט']);
      expect(Trip.fromJson({'id': 't', 'name': 'n', 'start_date': '2027-03-13', 'end_date': '2027-03-18'}).stops, isEmpty);
    });

    testWidgets('לינה: nights bar, hotels by city, a gap to fill', (tester) async {
      await phone(tester);
      await tester.pumpWidget(_app(const StaysScreen(tripId: 't1')));
      await tester.pumpAndSettle();
      expect(find.text('5 מתוך 5 מכוסים'), findsOneWidget);
      expect(find.text('Hotel Motel One Wien'), findsWidgets);
      expect(find.text('בהוצאות ✓'), findsOneWidget);
      expect(find.text('אישור הזמנה · Motel One'), findsOneWidget);
      expect(find.text('וינה'), findsWidgets);
      await expectLater(find.byType(StaysScreen), matchesGoldenFile('goldens/stays.png'));

      await tester.scrollUntilVisible(
        find.text('לתשלום במקום. אחרי התשלום זה ייכנס להוצאות.'),
        300,
        scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down),
      );
      expect(find.text('לתשלום במקום. אחרי התשלום זה ייכנס להוצאות.'), findsOneWidget);
    });

    testWidgets('a night with no bed offers a hotel or a night on the way', (tester) async {
      await phone(tester);
      await tester.pumpWidget(_app(const StaysScreen(tripId: 't1'), stays: [_stays[0]]));
      await tester.pumpAndSettle();
      expect(find.text('2 מתוך 5 מכוסים'), findsOneWidget);
      expect(find.textContaining('חסרה לינה ללילה של'), findsOneWidget);
      await tester.tap(find.text('+ מלון ללילה הזה'));
      await tester.pumpAndSettle();
      expect(find.text('מלון חדש'), findsOneWidget);
      expect(find.text('לילה אחד'), findsOneWidget);
    });

    testWidgets('the hotel form', (tester) async {
      await phone(tester);
      await tester.pumpWidget(_app(Scaffold(body: StaySheet(tripId: 't1', trip: _trip, draft: StayDraft.of(_stays[0])))));
      await tester.pumpAndSettle();
      expect(find.text('עריכת מלון'), findsOneWidget);
      expect(find.text('2 לילות'), findsOneWidget);
      await expectLater(find.byType(StaySheet), matchesGoldenFile('goldens/stay_sheet.png'));
    });
  });

  group('timeline', () {
    test('timed stops by time, the rest any time', () {
      final days = buildTimeline(tripData);
      expect(days.length, 5);
      expect(days[1].timed.map((e) => e.item.id), ['i1', 'i2', 'i3']);
      expect(days[1].timed.first.end, 9 * 60 + 30 + 90);
      expect(days[2].anytime.single.item.title, 'סיור בפרלמנט');
      expect(days[0].isEmpty, isTrue);
    });

    test('walks when close, rides when far', () {
      final walk = legBetween(places[2], places[0]); // Szimpla to the Bastion, ~2.3 km of streets
      final near = legBetween(
        const Place(id: 'a', name: 'a', category: PlaceCategory.food, lat: 47.4970, lng: 19.0633),
        const Place(id: 'b', name: 'b', category: PlaceCategory.food, lat: 47.5010, lng: 19.0633),
      );
      expect(walk!.walk, isFalse);
      expect(near!.walk, isTrue);
      expect(near.minutes, inInclusiveRange(5, 10));
      expect(legBetween(places[0], places[3]), isNull, reason: 'no location');
    });

    testWidgets('ציר זמן: days, times, the way between stops', (tester) async {
      await phone(tester);
      await tester.pumpWidget(_app(TimelineScreen(tripId: 't1', now: DateTime(2027, 3, 14, 15, 0))));
      await tester.pumpAndSettle();
      expect(find.text('היום'), findsOneWidget);
      expect(find.text('09:30'), findsOneWidget);
      expect(find.text('11:00'), findsOneWidget);
      expect(find.textContaining('תחבורה ציבורית'), findsWidgets);
      await expectLater(find.byType(TimelineScreen), matchesGoldenFile('goldens/timeline.png'));
    });
  });

  group('offline', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('trips-test'));
    tearDown(() async => dir.delete(recursive: true));

    test('a failed read shows the rows saved last time', () async {
      final cache = OfflineCache(root: () async => dir);
      final container = ProviderContainer(overrides: [offlineCacheProvider.overrideWithValue(cache)]);
      addTearDown(container.dispose);
      var online = true;
      final rows = FutureProvider.autoDispose<List<String>>(
        (ref) => readThrough(
          ref,
          user: 'u1',
          key: 'k',
          fetch: () async => online ? ['a', 'b'] : throw const SocketException('no signal'),
          parse: (json) => (json as List).cast<String>(),
        ),
      );
      final sub = container.listen(rows, (_, _) {});
      expect(await container.read(rows.future), ['a', 'b']);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(container.read(offlineProvider), isFalse);

      online = false;
      container.invalidate(rows);
      expect(await container.read(rows.future), ['a', 'b']);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(offlineProvider), isTrue);
      sub.close();

      // Another user's phone copy is theirs alone.
      expect(await cache.read('u2', 'k'), isNull);
    });

    test('with nothing saved, the error stands', () async {
      final container = ProviderContainer(
        overrides: [offlineCacheProvider.overrideWithValue(OfflineCache(root: () async => dir))],
        retry: (_, _) => null,
      );
      addTearDown(container.dispose);
      final rows = FutureProvider.autoDispose<int>(
        (ref) => readThrough(ref, user: 'u1', key: 'none', fetch: () async => throw const SocketException('x'), parse: (j) => j as int),
      );
      final sub = container.listen(rows, (_, _) {});
      await expectLater(container.read(rows.future), throwsA(isA<SocketException>()));
      sub.close();
    });

    test('expenses added without signal wait in a file and show an estimate', () async {
      var changes = 0;
      final outbox = Outbox(user: 'u1', root: () async => dir, onChange: () => changes++);
      final pending = PendingExpense(
        id: newRowId(),
        tripId: 't1',
        home: 'ILS',
        createdAt: DateTime(2027, 3, 14, 12),
        fields: {
          'amount': 12,
          'currency': 'EUR',
          'category': 'food',
          'description': 'קפה',
          'paid_by': 'u1',
          'spent_on': '2027-03-14',
          'is_shared': true,
          'itinerary_item_id': null,
          'place_id': null,
        },
      );
      await outbox.add(pending);
      expect(changes, 1);
      final again = Outbox(user: 'u1', root: () async => dir);
      expect((await again.all()).single.id, pending.id);
      expect(await Outbox(user: 'u2', root: () async => dir).all(), isEmpty);

      final shown = pending.toExpense(_expenses);
      expect(shown.pending, isTrue);
      expect(shown.rateToHome, 3.95, reason: 'the last EUR rate the trip used');
      expect(shown.home, 47.4);

      await outbox.remove(pending.id);
      expect(await outbox.all(), isEmpty);
      expect(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$').hasMatch(newRowId()), isTrue);
    });

    testWidgets('a waiting expense is marked in the ledger', (tester) async {
      await phone(tester);
      final waiting = PendingExpense(
        id: 'w1',
        tripId: 't1',
        home: 'ILS',
        createdAt: DateTime(2027, 3, 14, 12),
        fields: const {
          'amount': 12,
          'currency': 'EUR',
          'category': 'food',
          'description': 'קפה ועוגה',
          'paid_by': 'u1',
          'spent_on': '2027-03-14',
          'is_shared': true,
        },
      ).toExpense(_expenses);
      await tester.pumpWidget(
        _app(
          ExpensesScreen(tripId: 't1', now: DateTime(2027, 3, 14, 18)),
          expenses: [..._expenses, waiting],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('קפה ועוגה'), findsOneWidget);
      expect(find.text('שמורה בטלפון, תישמר כשיחזור החיבור'), findsOneWidget);
    });
  });
}
