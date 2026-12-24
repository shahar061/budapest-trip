import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/add/add_place_sheet.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/place_match.dart';
import 'package:trips/src/data/place_sources.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/trip_actions.dart';
import 'package:trips/src/imports/imports_screen.dart';
import 'package:trips/src/imports/join_sheet.dart';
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

final _db = SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false));

/// Records saves instead of calling Supabase.
class _FakeActions extends TripActions {
  _FakeActions() : super(_db);

  List<String>? saved;
  Map<String, String>? joins;
  (String place, String? link, String? note)? added;
  (String place, DateTime day)? scheduled;

  @override
  Future<({int added, int joined})> addCandidates({
    required String tripId,
    required VideoImport from,
    required List<Candidate> candidates,
    Map<String, String> joins = const {},
  }) async {
    saved = [for (final c in candidates) c.id];
    this.joins = {for (final c in candidates) c.id: ?joins[c.id]};
    return (added: saved!.length - this.joins!.length, joined: this.joins!.length);
  }

  @override
  Future<void> addToPlace({required String tripId, required Place place, String? link, String? note}) async =>
      added = (place.id, link, note);

  @override
  Future<void> addToDay({
    required String tripId,
    required String placeId,
    required DateTime day,
    required double sortOrder,
    String? startTime,
    DayPart? part,
  }) async => scheduled = (placeId, day);
}

const _basilica = Place(
  id: 'basilica',
  name: 'בזיליקת סנט סטיבן',
  category: PlaceCategory.sight,
  source: 'suggestion',
  address: 'Szent István tér 1, 1051',
  notes: 'Szent István-bazilika · אפשר לעלות לכיפה לתצפית.',
  lat: 47.50090,
  lng: 19.05390,
);
const _advent = Place(
  id: 'advent',
  name: 'שוק האדוונט ליד הבזיליקה',
  category: PlaceCategory.market,
  source: 'suggestion',
  address: 'Szent István tér, 1051',
  notes: 'Adventi Bazár · מופע אורות על חזית הבזיליקה ומשטח החלקה קטן.',
  lat: 47.50060,
  lng: 19.05300,
);
const _vorosmarty = Place(
  id: 'vorosmarty',
  name: 'שוק חג המולד בכיכר ורשמרטי',
  category: PlaceCategory.market,
  source: 'suggestion',
  notes: 'Vörösmarty téri karácsonyi vásár · יין חם ודוכני מלאכת יד.',
  lat: 47.49650,
  lng: 19.05050,
);
const _gerbeaud = Place(
  id: 'gerbeaud',
  name: 'ז׳רבו',
  category: PlaceCategory.food,
  notes: 'Gerbeaud · קונדיטוריה היסטורית.',
  lat: 47.49690,
  lng: 19.05040,
);
const _bagel = Place(
  id: 'bagel',
  name: 'Best Bagel Váci',
  category: PlaceCategory.food,
  source: 'manual',
  address: 'Váci utca 73, Budapest 5',
  lat: 47.4885,
  lng: 19.0563,
);
const _pool = [_basilica, _advent, _vorosmarty, _gerbeaud, _bagel];
final _data = TripData(trip: trip, places: _pool, items: const []);

const _finds = [
  Candidate(
    id: 'c1',
    videoId: 'v1',
    name: 'St. Stephen’s Basilica',
    matchedName: 'Hungarian State Opera House (Saint Stephen\'s Basilica)',
    category: PlaceCategory.sight,
    status: 'pending',
    quote: 'השוק הכי יפה בעיר',
    lat: 47.50094,
    lng: 19.05388,
  ),
  Candidate(
    id: 'c2',
    videoId: 'v1',
    name: 'Vörösmarty Square',
    matchedName: 'Vorosmarty Square (Vörösmarty tér)',
    category: PlaceCategory.market,
    status: 'pending',
    quote: 'שוק הכריסמס הגדול',
    lat: 47.49600,
    lng: 19.05110,
  ),
  Candidate(
    id: 'c3',
    videoId: 'v1',
    name: 'Ferris Wheel of Budapest',
    category: PlaceCategory.sight,
    status: 'pending',
    quote: 'תעלו על הגלגל הענק שצופה לכל העיר',
    lat: 47.4985,
    lng: 19.0525,
  ),
  Candidate(
    id: 'c4',
    videoId: 'v1',
    name: 'Lumina Park Budapest',
    matchedName: 'Lumina park',
    category: PlaceCategory.sight,
    status: 'pending',
    quote: 'פארק קסום עם תערוכת אורות צבעונית',
  ),
];

VideoImport _import(String id, String platform, String title, {String? url, String? summary}) => VideoImport(
  id: id,
  status: 'ready',
  createdAt: DateTime(2026, 12, 20),
  platform: platform,
  title: title,
  url: url,
  summary: summary,
);

final _tiktok = _import('v1', 'tiktok', 'טיול כריסמס מושלם בבודפשט', url: 'https://www.tiktok.com/@x/video/1');
final _upload = _import('v2', 'upload', 'שוקו חם בדוכן של לינדט');

Widget _app(
  Widget child, {
  TripData? data,
  TripActions? actions,
  List<Candidate> finds = _finds,
  Map<String, List<PlaceSource>> sources = const {},
}) => ProviderScope(
  overrides: [
    supabaseProvider.overrideWithValue(_db),
    tripDataProvider.overrideWith((ref, id) async => data ?? _data),
    tripSourcesProvider.overrideWith((ref, id) async => sources),
    sourceImportProvider.overrideWith((ref, id) async => _tiktok),
    importsProvider.overrideWith((ref, id) async => const []),
    importDetailProvider.overrideWith((ref, id) => Stream.value(ImportDetail(_tiktok, finds))),
    miniMapProvider.overrideWithValue((lat, lng) => const ColoredBox(color: Color(0xFFEEF0E6))),
    if (actions != null) tripActionsProvider.overrideWithValue(actions),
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

  group('finding a place in the pool', () {
    String? match(Candidate c) => findCandidateInPool(c, _data)?.id;
    String? named(String name, {double? lat, double? lng}) =>
        findInPool([name], _pool, lat: lat, lng: lng, cities: ['Budapest'])?.id;

    test('an English find on the spot of a Hebrew place', () => expect(match(_finds[0]), 'basilica'));
    test('a telling word in the local name beats a nearer place', () => expect(match(_finds[1]), 'vorosmarty'));
    test('new places stay new', () {
      expect(match(_finds[2]), isNull);
      expect(match(_finds[3]), isNull);
    });
    test('the same name matches without accents or a location', () {
      expect(named('best bagel vaci'), 'bagel');
      expect(named('Gerbeaud'), 'gerbeaud');
    });
    test('the same name across town is another branch', () {
      expect(named('Best Bagel Váci', lat: 47.53, lng: 19.08), isNull);
    });
    test('next door with another name, both in English, is another place', () {
      expect(named('Bone Daddies', lat: 47.4885, lng: 19.0563), isNull);
    });
    test('a shared kind or city is not a match', () {
      expect(named('Budapest Christmas Market', lat: 47.4980, lng: 19.0520), isNull);
    });
  });

  test('sources are grouped by place, one for each import', () {
    Map<String, dynamic> row(String place, String id, String? quote) => {
      'place_id': place,
      'quote': quote,
      'video_imports': {'id': id, 'status': 'ready', 'created_at': '2026-12-20T10:00:00Z', 'platform': 'tiktok'},
    };
    final got = sourcesByPlace([
      row('p1', 'v1', 'א'),
      row('p1', 'v2', null),
      row('p1', 'v1', 'ב'),
      row('p2', 'v1', 'א'),
      {'place_id': 'p2', 'quote': 'x', 'video_imports': null},
    ]);
    expect(got['p1']!.map((s) => (s.import.id, s.quotes.join('|'))), [('v1', 'א|ב'), ('v2', '')]);
    expect(got['p2'], hasLength(1));
  });

  test('a quote kept as the notes is not shown twice', () {
    final sources = [
      PlaceSource(import: _tiktok, quotes: const ['טעים']),
    ];
    Place p(String? notes) => Place(id: 'x', name: 'x', category: PlaceCategory.food, notes: notes);
    expect(ownNotes(p('טעים'), sources), isNull);
    expect(ownNotes(p('טעים\nלהזמין מקום'), sources), 'להזמין מקום');
    expect(ownNotes(p('להזמין מקום'), sources), 'להזמין מקום');
    expect(ownNotes(p(null), sources), isNull);
  });

  test('links know their platform', () {
    expect(platformOfLink('https://vm.tiktok.com/ZM1/'), 'tiktok');
    expect(platformOfLink('https://www.instagram.com/reel/1/'), 'instagram');
    expect(platformOfLink('https://nottiktok.com/1'), 'article');
  });

  testWidgets('an import shows what it will join, and the user can change it', (tester) async {
    await phone(tester);
    final actions = _FakeActions();
    await tester.pumpWidget(_app(const ImportScreen(tripId: 't1', importId: 'v1'), actions: actions));
    await tester.pumpAndSettle();

    expect(find.text('כבר אצלכם במאגר'), findsOneWidget);
    expect(find.text('מצטרף אל בזיליקת סנט סטיבן', findRichText: true), findsOneWidget);
    expect(find.text('מצטרף אל שוק חג המולד בכיכר ורשמרטי', findRichText: true), findsOneWidget);
    expect(find.text('עדכון 2 מקומות והוספת 2'), findsOneWidget);
    await expectLater(find.byType(ImportScreen), matchesGoldenFile('goldens/import_joins.png'));

    await tester.tap(find.text('שינוי').first);
    await tester.pumpAndSettle();
    expect(find.byType(JoinSheet), findsOneWidget);
    await tester.tap(find.text('שוק האדוונט ליד הבזיליקה'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(JoinSheet), matchesGoldenFile('goldens/join_sheet.png'));
    await tester.tap(find.text('לצרף אל שוק האדוונט ליד הבזיליקה'));
    await tester.pumpAndSettle();
    expect(find.text('מצטרף אל שוק האדוונט ליד הבזיליקה', findRichText: true), findsOneWidget);

    await tester.tap(find.text('עדכון 2 מקומות והוספת 2'));
    await tester.pumpAndSettle();
    expect(actions.saved, ['c1', 'c2', 'c3', 'c4']);
    expect(actions.joins, {'c1': 'advent', 'c2': 'vorosmarty'});
    expect(find.text('2 מקומות עודכנו, 2 נוספו'), findsOneWidget);
  });

  testWidgets('a wrong match can become a new place, and a missed one can join', (tester) async {
    await phone(tester);
    final actions = _FakeActions();
    await tester.pumpWidget(
      _app(const ImportScreen(tripId: 't1', importId: 'v1'), actions: actions, finds: [_finds[0], _finds[3]]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('שינוי'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('אף אחד מהם'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'להוסיף כמקום חדש'));
    await tester.pumpAndSettle();
    expect(find.text('הוספה למאגר (2)'), findsOneWidget);

    // Lumina has no location, so nothing is near: it is found by name.
    await tester.tap(find.text('כבר יש לנו אותו?').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'bagel');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Best Bagel Váci'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('לצרף אל Best Bagel Váci'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('עדכון מקום אחד והוספת 1'));
    await tester.pumpAndSettle();
    expect(actions.saved, ['c1', 'c4']);
    expect(actions.joins, {'c4': 'bagel'});
  });

  testWidgets('a place lists every source under its own notes', (tester) async {
    await phone(tester);
    await tester.pumpWidget(
      _app(
        const Scaffold(body: PlaceSheet(tripId: 't1', placeId: 'advent')),
        sources: {
          'advent': [
            PlaceSource(import: _tiktok, quotes: const ['השוק הכי יפה בעיר']),
            PlaceSource(import: _upload, quotes: const ['אסור לכם לפספס את הדוכן של לינדט בשוק הבזיליקה.']),
          ],
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('מופע אורות'), findsOneWidget);
    expect(find.text('2 מקורות'), findsOneWidget);
    expect(find.text('לצפייה בטיקטוק'), findsOneWidget);
    await expectLater(find.byType(PlaceSheet), matchesGoldenFile('goldens/place_sources.png'));
  });

  testWidgets('typing a place that is in the pool updates it, on the day being planned', (tester) async {
    await phone(tester);
    final actions = _FakeActions();
    final day = trip.days[1];
    await tester.pumpWidget(_app(Scaffold(body: AddPlaceSheet(tripId: 't1', day: day)), actions: actions));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'best bagel vaci');
    await tester.pumpAndSettle();
    expect(find.text('המקום הזה כבר במאגר'), findsOneWidget);
    expect(find.text('קטגוריה'), findsNothing);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await expectLater(find.byType(AddPlaceSheet), matchesGoldenFile('goldens/add_place_existing.png'));

    await tester.enterText(find.byType(TextField).at(1), 'https://www.tiktok.com/@x/video/2');
    await tester.enterText(find.byType(TextField).at(2), 'לבוא רעבים');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('עדכון המקום הקיים'));
    await tester.tap(find.text('עדכון המקום הקיים'));
    await tester.pumpAndSettle();
    expect(actions.added, ('bagel', 'https://www.tiktok.com/@x/video/2', 'לבוא רעבים'));
    expect(actions.scheduled, ('bagel', day));
  });

  testWidgets('a place that only shares the name can still be added as new', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(const Scaffold(body: AddPlaceSheet(tripId: 't1'))));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Gerbeaud');
    await tester.pumpAndSettle();
    // Nothing to add yet.
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'עדכון המקום הקיים')).onPressed, isNull);
    await tester.tap(find.text('זה מקום אחר, להוסיף כחדש'));
    await tester.pumpAndSettle();
    expect(find.text('הוספה למאגר'), findsOneWidget);
    expect(find.text('קטגוריה'), findsOneWidget);
  });
}
