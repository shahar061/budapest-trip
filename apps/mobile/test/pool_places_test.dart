import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/trip_actions.dart';
import 'package:trips/src/place/mini_map.dart';
import 'package:trips/src/place/place_sheet.dart';
import 'package:trips/src/pool/pool_screen.dart';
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

/// Records deletes instead of calling Supabase.
class _FakeActions extends TripActions {
  _FakeActions() : super(_db);

  final deleted = <String>[];

  @override
  Future<void> deletePlace(String placeId) async => deleted.add(placeId);
}

/// The video place, with the import it came from and what the video said about it.
const _fromVideo = Place(
  id: 'p2',
  name: 'מרחצאות סצ׳ני',
  category: PlaceCategory.baths,
  source: 'video',
  lat: 47.5186,
  lng: 19.0823,
  address: 'Állatkerti krt. 9-11',
  notes: 'הכי שווה להגיע בערב',
  url: 'https://www.tiktok.com/@x/video/1',
  sourceVideoId: 'v1',
);

final _data = TripData(trip: trip, places: [places[0], _fromVideo, places[2], places[3]], items: items);

Widget _app(Widget child, {TripActions? actions}) => ProviderScope(
  overrides: [
    supabaseProvider.overrideWithValue(_db),
    tripDataProvider.overrideWith((ref, id) async => _data),
    sourceImportProvider.overrideWith(
      (ref, id) async => VideoImport(
        id: 'v1',
        status: 'ready',
        createdAt: DateTime(2027, 1, 1),
        url: 'https://www.tiktok.com/@x/video/1',
        platform: 'tiktok',
        title: '10 דברים בבודפשט',
      ),
    ),
    miniMapProvider.overrideWithValue(
      (lat, lng) => ColoredBox(color: const Color(0xFFEEF0E6), child: Text('map $lat,$lng')),
    ),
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

  test('a place knows its stops on the schedule', () {
    expect(_data.itemsFor('p2').map((i) => i.id), ['i2']);
    expect(_data.itemsFor('p4'), isEmpty);
  });

  test('places read the import they came from', () {
    final p = Place.fromJson({'id': 'x', 'name': 'n', 'category': 'food', 'source_video_id': 'v9'});
    expect(p.sourceVideoId, 'v9');
    expect(Place.columns, contains('source_video_id'));
  });

  testWidgets('the pool counts places without a location', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(const PoolScreen(tripId: 't1')));
    await tester.pumpAndSettle();
    expect(find.text('מקום אחד בלי מיקום'), findsOneWidget); // השוק הגדול
  });

  testWidgets('tapping a card opens its sheet with the map and where we found it', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(const PoolScreen(tripId: 't1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('מרחצאות סצ׳ני'));
    await tester.pumpAndSettle();

    expect(find.byType(PlaceSheet), findsOneWidget);
    expect(find.text('Állatkerti krt. 9-11'), findsWidgets);
    expect(find.text('map 47.5186,19.0823'), findsOneWidget);
    expect(find.text('משובץ ביום 2 · 14.3'), findsOneWidget);
    expect(find.text('טיקטוק · 10 דברים בבודפשט'), findsOneWidget);
    expect(find.text('״הכי שווה להגיע בערב״'), findsOneWidget);
    expect(find.text('לצפייה בטיקטוק'), findsOneWidget);
    expect(find.text('פתיחה בגוגל מפות'), findsOneWidget);
    await expectLater(find.byType(PlaceSheet), matchesGoldenFile('goldens/place_sheet.png'));
  });

  testWidgets('a place without a location offers to find one', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(const PoolScreen(tripId: 't1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('השוק הגדול'));
    await tester.pumpAndSettle();
    expect(find.text('מצאו מיקום'), findsOneWidget);
    expect(find.text('תיקון מיקום'), findsNothing);
    expect(find.text('חיפוש בגוגל מפות'), findsOneWidget);
  });

  test('Google Maps opens on the point, or searches by name without one', () {
    expect(placeMapsUri(_fromVideo).toString(), 'https://www.google.com/maps/search/?api=1&query=47.5186%2C19.0823');
    expect(placeMapsUri(places[3]).queryParameters['query'], 'השוק הגדול');
  });

  testWidgets('deleting a scheduled place asks first and can be undone', (tester) async {
    await phone(tester);
    final actions = _FakeActions();
    await tester.pumpWidget(_app(const PoolScreen(tripId: 't1'), actions: actions));
    await tester.pumpAndSettle();
    await tester.tap(find.text('מרחצאות סצ׳ני'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('מחיקה'));
    await tester.pumpAndSettle();

    expect(find.textContaining('המקום משובץ ביום 2 · 14.3'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'מחיקה'));
    await tester.pumpAndSettle();

    expect(find.byType(PlaceSheet), findsNothing);
    expect(find.text('מרחצאות סצ׳ני'), findsNothing);
    expect(find.text('מרחצאות סצ׳ני נמחק מהמאגר ומהלו״ז'), findsOneWidget);
    await tester.tap(find.text('ביטול'));
    await tester.pumpAndSettle();

    expect(find.text('מרחצאות סצ׳ני'), findsOneWidget);
    expect(actions.deleted, isEmpty);
  });

  testWidgets('a delete happens once the undo bar is gone', (tester) async {
    await phone(tester);
    final actions = _FakeActions();
    await tester.pumpWidget(_app(const PoolScreen(tripId: 't1'), actions: actions));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('השוק הגדול'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('מחיקה מהמאגר'));
    await tester.pumpAndSettle();

    expect(find.text('השוק הגדול נמחק מהמאגר'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(actions.deleted, ['p4']);
  });
}
