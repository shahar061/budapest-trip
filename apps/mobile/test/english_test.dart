import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/add/add_place_sheet.dart';
import 'package:trips/src/add/add_to_day_sheet.dart';
import 'package:trips/src/add/import_sheet.dart';
import 'package:trips/src/checklist/checklist_screen.dart';
import 'package:trips/src/checklist/checklist_sheets.dart';
import 'package:trips/src/data/checklist.dart';
import 'package:trips/src/data/checklist_ideas.dart';
import 'package:trips/src/data/cover.dart';
import 'package:trips/src/data/destinations.dart';
import 'package:trips/src/data/documents.dart';
import 'package:trips/src/data/errors.dart';
import 'package:trips/src/data/expenses.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/offline_cache.dart';
import 'package:trips/src/data/place_sources.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/stays.dart';
import 'package:trips/src/data/web_api.dart';
import 'package:trips/src/documents/documents_screen.dart';
import 'package:trips/src/documents/upload_sheet.dart';
import 'package:trips/src/expenses/expense_sheet.dart';
import 'package:trips/src/expenses/expenses_screen.dart';
import 'package:trips/src/imports/ai_permission.dart';
import 'package:trips/src/imports/imports_screen.dart';
import 'package:trips/src/imports/join_sheet.dart';
import 'package:trips/src/notifications/countdown.dart';
import 'package:trips/src/notifications/countdown_service.dart';
import 'package:trips/src/notifications/notifications_screen.dart';
import 'package:trips/src/place/mini_map.dart';
import 'package:trips/src/place/place_sheet.dart';
import 'package:trips/src/pool/pool_screen.dart';
import 'package:trips/src/share/share_intake.dart';
import 'package:trips/src/share/share_screen.dart';
import 'package:trips/src/stays/stay_sheet.dart';
import 'package:trips/src/stays/stays_screen.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/timeline/timeline_screen.dart';
import 'package:trips/src/today/today_screen.dart';
import 'package:trips/src/trips/new_trip_screen.dart';
import 'package:trips/src/trips/trip_switcher.dart';

import 'helpers.dart' show en, he;

final _hebrew = RegExp('[\u0590-\u05FF]');

Future<void> _loadFonts() async {
  final loader = FontLoader('Rubik');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
  }
  await loader.load();
  await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

final _db = SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false));

final _trip = Trip(
  id: 't1',
  name: 'Budapest',
  startDate: DateTime(2027, 3, 13),
  endDate: DateTime(2027, 3, 17),
  destination: 'Budapest',
  localCurrency: 'HUF',
  countryCodes: const ['HU'],
  stops: const ['Budapest'],
);

const _places = [
  Place(id: 'p1', name: 'Margaret Island', category: PlaceCategory.sight, source: 'article', address: 'Margitsziget', lat: 47.527, lng: 19.047, sourceVideoId: 'v1'),
  Place(id: 'p2', name: 'Széchenyi Baths', category: PlaceCategory.baths, source: 'video', lat: 47.5186, lng: 19.0823, notes: 'Bring flip-flops'),
  Place(id: 'p3', name: 'Szimpla Kert', category: PlaceCategory.nightlife, address: 'Kazinczy u. 14', lat: 47.4970, lng: 19.0633),
  Place(id: 'p4', name: 'Great Market Hall', category: PlaceCategory.market),
  Place(id: 'p5', name: 'Menza', category: PlaceCategory.food, lat: 47.503, lng: 19.062),
  Place(id: 'p6', name: 'Vaci utca', category: PlaceCategory.shopping, lat: 47.493, lng: 19.053),
  Place(id: 'p7', name: 'Somewhere', category: PlaceCategory.other),
];

final _day = DateTime(2027, 3, 14);
final _now = DateTime(2027, 3, 14, 11, 20);

final _items = [
  ItineraryItem(id: 'i1', day: _day, sortOrder: 1, kind: 'place', placeId: 'p1', startTime: '09:30', durationMinutes: 90),
  ItineraryItem(id: 'i2', day: _day, sortOrder: 2, kind: 'place', placeId: 'p2', startTime: '13:30', durationMinutes: 120, travelMode: TravelMode.transit),
  ItineraryItem(id: 'i3', day: _day, sortOrder: 3, kind: 'place', placeId: 'p3', startTime: '20:00', durationMinutes: 150, travelMode: TravelMode.walk),
  ItineraryItem(id: 'i4', day: _day, sortOrder: 4, kind: 'transport', title: 'Tram 2', durationMinutes: 45, travelMode: TravelMode.car),
  ItineraryItem(id: 'i5', day: DateTime(2027, 3, 13), sortOrder: 1, kind: 'flight', title: 'W6 2326', startTime: '07:00', durationMinutes: 60),
  ItineraryItem(id: 'i6', day: DateTime(2027, 3, 13), sortOrder: 2, kind: 'lodging', title: 'Hotel'),
  ItineraryItem(id: 'i7', day: DateTime(2027, 3, 13), sortOrder: 3, kind: 'note', title: 'Buy tickets'),
];

final _data = TripData(trip: _trip, places: _places, items: _items);

const _members = [Member(userId: 'u1', displayName: 'Dana'), Member(userId: 'u2', displayName: 'Noa')];

Expense _expense(String id, ExpenseCategory c, int day, {bool shared = true, bool pending = false, String? description}) => Expense(
  id: id,
  amount: 1200,
  currency: 'HUF',
  rateToHome: 0.0101,
  category: c,
  paidBy: 'u1',
  spentOn: DateTime(2027, 3, day),
  isShared: shared,
  createdAt: DateTime(2027, 3, day, 10),
  description: description,
  pending: pending,
);

final _expenses = [
  for (final (i, c) in ExpenseCategory.values.indexed) _expense('e$i', c, 12 + i % 3, shared: i.isEven, pending: i == 1),
];

final _docs = [
  for (final k in DocumentKind.values)
    TripDocument(
      id: 'd-${k.name}',
      kind: k,
      title: 'File ${k.index}',
      storagePath: 't1/${k.name}.pdf',
      createdAt: DateTime(2027, 2, 1),
      sizeBytes: 182000,
      relevantOn: k == DocumentKind.ticket ? _day : null,
      isSensitive: k == DocumentKind.passport,
      availableOffline: k == DocumentKind.flight,
      stayId: k == DocumentKind.lodging ? 's1' : null,
    ),
];

final _stays = [
  Stay(
    id: 's1',
    name: 'Hotel Moments',
    stopIndex: 0,
    checkIn: DateTime(2027, 3, 13),
    checkOut: DateTime(2027, 3, 15),
    checkInTime: '15:00',
    confirmation: '4821',
    phone: '+36 1 611 7000',
    url: 'https://booking.com/x',
    price: 312,
    currency: 'EUR',
    payment: StayPayment.atProperty,
    freeCancelUntil: DateTime(2027, 3, 6),
    createdAt: DateTime(2027, 1, 1),
  ),
  Stay(id: 's2', name: 'Another', checkIn: DateTime(2027, 3, 14), checkOut: DateTime(2027, 3, 15), createdAt: DateTime(2027, 1, 1), price: 90, currency: 'EUR', payment: StayPayment.paid),
];

final _list = Checklist(
  hasHotel: true,
  items: [for (final (i, d) in checklistIdeas(en, _trip).indexed) ChecklistItem(id: 'c$i', kind: d.kind, section: d.section, title: d.title, dueDaysBefore: d.dueDaysBefore, perPerson: d.perPerson, auto: d.auto)],
  checks: const [ChecklistCheck(itemId: 'c0', userId: 'u1'), ChecklistCheck(itemId: 'c2', userId: 'u2')],
);

VideoImport _import(String status, {String platform = 'tiktok', String? error}) => VideoImport(
  id: 'v1',
  status: status,
  createdAt: DateTime(2027, 2, 1),
  url: 'https://vt.tiktok.com/x',
  platform: platform,
  error: error,
);

const _finds = [
  Candidate(id: 'f1', videoId: 'v1', name: 'Margaret Island', category: PlaceCategory.sight, status: 'pending', quote: 'Lovely park', lat: 47.527, lng: 19.047),
  Candidate(id: 'f2', videoId: 'v1', name: 'New Cafe', category: PlaceCategory.food, status: 'pending', quote: 'Best cake'),
  Candidate(id: 'f3', videoId: 'v1', name: 'Menza', category: PlaceCategory.food, status: 'accepted', placeId: 'p5'),
];

class _Quiet extends CountdownNotifications {
  @override
  Future<bool> allowed() async => false;
}

/// Every word on the screen: texts, hints, tooltips and what a screen reader says.
Iterable<String> _words(WidgetTester tester) sync* {
  for (final w in tester.allWidgets) {
    if (w is RichText) yield w.text.toPlainText();
    if (w is Tooltip && w.message != null) yield w.message!;
    if (w is Icon && w.semanticLabel != null) yield w.semanticLabel!;
    if (w is Semantics) yield* [w.properties.label, w.properties.hint, w.properties.value].nonNulls;
  }
}

void main() {
  setUpAll(_loadFonts);

  // The language the screens are shown in; the group for the other languages changes it.
  var shown = en;
  late SharedPreferences prefs;
  setUp(() async {
    shown = en;
    SharedPreferences.setMockInitialValues({'language': 'en'});
    prefs = await SharedPreferences.getInstance();
  });

  Future<void> show(WidgetTester tester, Widget screen, {VideoImport? import, bool empty = false, double height = 2600}) async {
    tester.view.physicalSize = Size(390 * 2, height * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final data = empty ? TripData(trip: _trip, places: const [], items: const []) : _data;
    await tester.pumpWidget(
      ProviderScope(
        // A new scope each time, so nothing is left from the screen before.
        key: UniqueKey(),
        overrides: [
          supabaseProvider.overrideWithValue(_db),
          prefsProvider.overrideWithValue(prefs),
          countdownNotificationsProvider.overrideWithValue(_Quiet()),
          tripsProvider.overrideWith((ref) async => [_trip]),
          tripDataProvider.overrideWith((ref, id) async => data),
          membersProvider.overrideWith((ref, id) async => _members),
          meProvider.overrideWithValue('u1'),
          currentUserIdProvider.overrideWithValue('u1'),
          expensesProvider.overrideWith((ref, id) async => empty ? const [] : _expenses),
          documentsProvider.overrideWith((ref, id) async => empty ? const [] : _docs),
          offlineDocsProvider.overrideWith((ref, id) async => {'d-flight'}),
          staysProvider.overrideWith((ref, id) async => empty ? const [] : _stays),
          checklistProvider.overrideWith((ref, id) async => empty ? const Checklist(items: [], checks: []) : _list),
          coverPhotoProvider.overrideWith((ref, id) async => null),
          importsProvider.overrideWith((ref, id) async => empty ? const [] : [
            for (final s in ['queued', 'downloading', 'transcribing', 'extracting', 'ready', 'failed']) _import(s),
            for (final p in ['instagram', 'article', 'text', 'upload', 'other']) _import('downloading', platform: p),
          ]),
          importDetailProvider.overrideWith((ref, id) => Stream.value(ImportDetail(import ?? _import('ready'), empty ? const [] : _finds))),
          tripSourcesProvider.overrideWith((ref, id) async => {
            'p1': [for (final p in ['tiktok', 'instagram', 'article', 'text', 'upload', 'other']) PlaceSource(import: _import('ready', platform: p), quotes: const ['Lovely park'])],
          }),
          miniMapProvider.overrideWithValue((lat, lng) => const SizedBox.expand()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          locale: Locale(shown.localeName),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: screen,
        ),
      ),
    );
    // Not pumpAndSettle: a running import never stops animating.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(tester.takeException(), isNull);
    expect(_words(tester).where(_hebrew.hasMatch), isEmpty);
  }

  final ledger = Ledger(data: _data, expenses: _expenses, members: _members, me: 'u1');
  Widget sheet(Widget child) => Scaffold(body: child);

  final screens = <String, Widget>{
    'places': const PoolScreen(tripId: 't1'),
    'a place': sheet(const PlaceSheet(tripId: 't1', placeId: 'p1')),
    'a place without a location': sheet(const PlaceSheet(tripId: 't1', placeId: 'p4')),
    'import from a link': sheet(const ImportSheet(tripId: 't1')),
    'asking before AI reads an import': sheet(AiPermissionSheet(allow: en.aiAskAllowAndFind)),
    'imports': const ImportsScreen(tripId: 't1'),
    'an import': const ImportScreen(tripId: 't1', importId: 'v1'),
    'joining a find': sheet(JoinSheet(candidate: _finds.first, pool: _places)),
    'new place': sheet(AddPlaceSheet(tripId: 't1', day: _day)),
    'add to a day': sheet(AddToDaySheet(tripId: 't1', day: _day)),
    'schedule': TodayScreen(tripId: 't1', now: _now),
    'timeline': TimelineScreen(tripId: 't1', now: _now),
    'checklist tasks': ChecklistScreen(tripId: 't1', now: DateTime(2027, 3, 1)),
    'checklist packing': ChecklistScreen(tripId: 't1', now: DateTime(2027, 3, 1), startOnPacking: true),
    'checklist ideas': sheet(ChecklistIdeasSheet(tripId: 't1', trip: _trip, list: const Checklist(items: [], checks: []))),
    'stays': const StaysScreen(tripId: 't1'),
    'a stay': sheet(StaySheet(tripId: 't1', trip: _trip, draft: StayDraft.of(_stays.first))),
    'expenses': ExpensesScreen(tripId: 't1', now: _now),
    'an expense': sheet(ExpenseSheet(tripId: 't1', ledger: ledger, now: _now, expense: _expenses.first)),
    'expenses summary': sheet(SummarySheet(tripId: 't1', ledger: ledger)),
    'documents': DocumentsScreen(tripId: 't1', now: _now),
    'upload a document': sheet(UploadSheet(tripId: 't1', trip: _trip)),
    'notifications': NotificationsScreen(tripId: 't1', now: DateTime(2027, 3, 11)),
    'new trip': NewTripScreen(today: DateTime(2027, 1, 1)),
    'switch trip': Builder(builder: (context) => sheet(TripSwitcher(current: 't1', outer: context))),
  };

  group('no Hebrew in English:', () {
    for (final MapEntry(key: name, value: screen) in screens.entries) {
      testWidgets(name, (tester) async => show(tester, screen));
    }

    for (final name in ['places', 'imports', 'an import', 'add to a day', 'schedule', 'timeline', 'checklist tasks', 'checklist packing', 'stays', 'expenses', 'documents']) {
      testWidgets('$name, still empty', (tester) async => show(tester, screens[name]!, empty: true));
    }

    testWidgets('an import that runs or failed', (tester) async {
      for (final s in ['queued', 'downloading', 'transcribing', 'extracting']) {
        await show(tester, screens['an import']!, import: _import(s));
      }
      // The server's reason is in Hebrew.
      await show(tester, screens['an import']!, import: _import('failed', error: 'לא הצלחנו לפתוח את הקישור.'));
      expect(find.text(en.importUnreadableHint), findsOneWidget);
    });

    testWidgets('something shared to the app', (tester) async {
      shareInbox.value = 'https://vt.tiktok.com/x';
      addTearDown(() => shareInbox.value = null);
      await show(tester, const ShareScreen());
    });

    testWidgets('pasting text, and its error', (tester) async {
      await show(tester, screens['import from a link']!);
      await tester.tap(find.text(en.importNoLink));
      await tester.pump();
      await tester.tap(find.text(en.importFind));
      await tester.pump();
      expect(find.text('The text needs at least 80 characters.'), findsOneWidget);
      expect(_words(tester).where(_hebrew.hasMatch), isEmpty);
    });

    testWidgets("a place's long-press menu", (tester) async {
      await show(tester, screens['places']!);
      await tester.longPress(find.text('Great Market Hall'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Delete from the pool'), findsOneWidget);
      expect(_words(tester).where(_hebrew.hasMatch), isEmpty);
    });
  });

  // An overflowing row throws, so this also finds words that are too long for their place.
  for (final code in ['de', 'es', 'pt', 'it']) {
    group('no Hebrew and nothing cut off in $code:', () {
      setUp(() => shown = lookupAppLocalizations(Locale(code)));

      for (final MapEntry(key: name, value: screen) in screens.entries) {
        testWidgets(name, (tester) async => show(tester, screen));
      }

      for (final name in ['places', 'imports', 'an import', 'add to a day', 'schedule', 'timeline', 'checklist tasks', 'checklist packing', 'stays', 'expenses', 'documents']) {
        testWidgets('$name, still empty', (tester) async => show(tester, screens[name]!, empty: true));
      }

      testWidgets('looks right', (tester) async {
        await show(tester, screens['schedule']!, height: 844);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/today_$code.png'));
        await show(tester, screens['expenses']!, height: 844);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/expenses_$code.png'));
      });
    });
  }

  test('every language has every text, with the same values in it', () {
    Map<String, dynamic> read(String code) => jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map<String, dynamic>;
    Set<String> values(String text) => {for (final m in RegExp(r'\{(\w+)[,}]').allMatches(text.replaceAll(RegExp(r'=\d+\{\w+\}|other\{\w+\}'), ''))) m[1]!};
    final source = read('he')..removeWhere((key, _) => key.startsWith('@'));
    for (final locale in AppLocalizations.supportedLocales) {
      final texts = read(locale.languageCode)..removeWhere((key, _) => key.startsWith('@'));
      expect(texts.keys.toSet(), source.keys.toSet(), reason: locale.languageCode);
      for (final MapEntry(:key, :value) in texts.entries) {
        expect(values(value as String), values(source[key] as String), reason: '${locale.languageCode}: $key');
      }
    }
  });

  group('looks right in English:', () {
    for (final (name, file) in [('places', 'pool_en'), ('import from a link', 'import_link_en'), ('schedule', 'today_en')]) {
      testWidgets(name, (tester) async {
        await show(tester, screens[name]!, height: 844);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$file.png'));
      });
    }
  });

  test('reminders are written in English', () {
    for (final f in [
      const CountdownFacts(),
      for (final n in [0, 1, 4])
        CountdownFacts(openTasks: n, packed: n, toPack: 4, stays: _stays, documents: n, dayOne: const [('10:00', 'Menza'), ('20:00', 'Szimpla Kert')], weather: const Weather(maxC: 14, minC: 5, code: 61)),
    ]) {
      for (final r in plan(en, _trip, f, now: DateTime(2027))) {
        expect([r.title, r.body, r.action(en), r.kind.label(en), r.kind.what(en)].where(_hebrew.hasMatch), isEmpty);
      }
    }
    final r = write(en, _trip, Countdown.dayBefore, const CountdownFacts(documents: 1, weather: Weather(maxC: 14, minC: 5, code: 61)));
    expect(r.body, 'Budapest tomorrow: 5°–14°, light rain. 1 document is saved under Documents, even without signal.');
  });

  test("the server's Hebrew messages show only in Hebrew", () {
    final e = WebApiException.server(500, 'לא הצלחנו לשמור את הטקסט.');
    expect(errorText(e, he), 'לא הצלחנו לשמור את הטקסט.');
    expect(errorText(e, en), 'Something went wrong (500). Try again.');
    expect(errorText(WebApiException.server(401, null), en), 'You need to sign in again.');
    expect(errorText(const TripGoneException('t1'), en), 'This trip is no longer available');
  });

  test('lists of names', () {
    expect(joinNames(en, ['London', 'Manchester', 'Liverpool']), 'London, Manchester and Liverpool');
  });

  testWidgets('an idea already added in Hebrew is not offered again in English', (tester) async {
    final first = checklistIdeas(he, _trip).first;
    final list = Checklist(items: [ChecklistItem(id: 'c', kind: first.kind, section: first.section, title: first.title)], checks: const []);
    await show(tester, sheet(ChecklistIdeasSheet(tripId: 't1', trip: _trip, list: list)));
    expect(find.text(checklistIdeas(en, _trip).first.title), findsNothing);
    expect(find.text(en.ideaInsurance), findsOneWidget);
  });

  test('screens take their words from the translations', () {
    // Hebrew that is data, not words on a screen: matching names, and the language's own name.
    const data = {'place_match.dart', 'place_search.dart', 'checklist_ideas.dart', 'settings_screen.dart', 'l10n.dart'};
    final comment = RegExp(r'(^|\s)//.*');
    final found = [
      for (final f in Directory('lib/src').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && !data.contains(f.uri.pathSegments.last))
          for (final (i, line) in f.readAsLinesSync().indexed)
            if (_hebrew.hasMatch(line.replaceFirst(comment, ''))) '${f.path}:${i + 1}: ${line.trim()}',
    ];
    expect(found, isEmpty, reason: 'Add the text to lib/l10n/app_he.arb and app_en.arb instead.');
  });
}
