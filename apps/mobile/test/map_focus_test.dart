import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/map/map_canvas.dart';
import 'package:trips/src/map/map_focus.dart';
import 'package:trips/src/map/map_screen.dart';
import 'package:trips/src/place/mini_map.dart';
import 'package:trips/src/place/place_sheet.dart';
import 'package:trips/src/pool/pool_screen.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/today/stop_sheet.dart';

import 'helpers.dart';

/// What the map was last asked to draw.
late ({List<MapPin> pins, bool route, int? selected, MapFocus? focus}) _drawn;

Widget _canvas({
  required ({double lat, double lng})? center,
  required List<MapPin> pins,
  required bool route,
  required int? selected,
  required MapFocus? focus,
  required ValueChanged<int> onPinTap,
}) {
  _drawn = (pins: pins, route: route, selected: selected, focus: focus);
  return const SizedBox.expand();
}

String? get _selectedId => _drawn.selected == null ? null : _drawn.pins[_drawn.selected!].place.id;

/// The pool and map tabs, kept alive side by side as in the app.
Future<GoRouter> _open(WidgetTester tester, {required DateTime now, String at = 'pool'}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/t/t1/$at',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => shell,
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/t/t1/pool', builder: (context, state) => const PoolScreen(tripId: 't1'))],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/t/t1/map',
                builder: (context, state) => MapScreen(tripId: 't1', now: now, canvas: _canvas),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        supabaseProvider.overrideWithValue(
          SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false)),
        ),
        tripDataProvider.overrideWith((ref, id) async => tripData),
        miniMapProvider.overrideWithValue((lat, lng) => const SizedBox.expand()),
      ],
      child: MaterialApp.router(
        theme: buildTheme(),
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

Future<void> _showOnMap(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
  await tester.tap(find.text('הצגה במפה'));
  await tester.pumpAndSettle();
}

void main() {
  final tripDay = DateTime(2027, 3, 14, 10); // p1, p2, p3
  final emptyDay = DateTime(2027, 3, 15, 10);

  testWidgets('a place opens on the map tab, in the pool when the day does not have it', (tester) async {
    final router = await _open(tester, now: emptyDay);
    await _showOnMap(tester, 'סימפלה קרט');

    expect(find.byType(PlaceSheet), findsNothing);
    expect(router.state.uri.path, '/t/t1/map');
    expect(_drawn.route, isFalse);
    expect(_selectedId, 'p3');
    expect(_drawn.focus?.placeId, 'p3');
    // Its card is the one in the middle.
    expect(tester.getCenter(find.text('סימפלה קרט')).dx, inInclusiveRange(0, 390));
  });

  testWidgets('a stop of the day shown keeps the day', (tester) async {
    await _open(tester, now: tripDay);
    await _showOnMap(tester, 'מרחצאות סצ׳ני');
    expect(_drawn.route, isTrue);
    expect(_selectedId, 'p2');
  });

  testWidgets('asking again for the same place moves the map again, and picking a day lets go', (tester) async {
    final router = await _open(tester, now: emptyDay);
    await _showOnMap(tester, 'סימפלה קרט');
    final first = _drawn.focus;

    router.go('/t/t1/pool');
    await tester.pumpAndSettle();
    await _showOnMap(tester, 'מצודת הדייגים');
    expect(_selectedId, 'p1');

    router.go('/t/t1/pool');
    await tester.pumpAndSettle();
    await _showOnMap(tester, 'סימפלה קרט');
    expect(_selectedId, 'p3');
    expect(identical(_drawn.focus, first), isFalse);

    // Coming back by the tab bar changes nothing.
    final second = _drawn.focus;
    router.go('/t/t1/pool');
    await tester.pumpAndSettle();
    router.go('/t/t1/map');
    await tester.pumpAndSettle();
    expect(identical(_drawn.focus, second), isTrue);
    expect(_selectedId, 'p3');

    await tester.tap(find.text('כל המאגר')); // the day button in the search bar
    await tester.pumpAndSettle();
    await tester.tap(find.text('יום 2 · 14.3'));
    await tester.pumpAndSettle();
    expect(_drawn.focus, isNull);
    expect(_selectedId, 'p1');
  });

  testWidgets('a search or a category that hides the place is let go', (tester) async {
    final router = await _open(tester, now: tripDay, at: 'map');
    await tester.tap(find.byKey(const ValueKey('map-category-baths')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('map-search')), 'סצ');
    await tester.pumpAndSettle();
    expect(_drawn.pins.map((p) => p.place.id), ['p2']);

    router.go('/t/t1/pool');
    await tester.pumpAndSettle();
    await _showOnMap(tester, 'סימפלה קרט');
    expect(_drawn.route, isTrue);
    expect(_drawn.pins.length, 3);
    expect(_selectedId, 'p3');
    expect(_drawn.focus?.placeId, 'p3');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('map-search'))).controller!.text, isEmpty);
    expect(tester.getCenter(find.text('סימפלה קרט')).dx, inInclusiveRange(0, 390));
  });

  testWidgets('a category that has the place stays on', (tester) async {
    final router = await _open(tester, now: tripDay, at: 'map');
    await tester.tap(find.byKey(const ValueKey('map-category-baths')));
    await tester.pumpAndSettle();
    router.go('/t/t1/pool');
    await tester.pumpAndSettle();
    await _showOnMap(tester, 'מרחצאות סצ׳ני');
    expect(_drawn.pins.map((p) => p.place.id), ['p2']);
    expect(_selectedId, 'p2');
  });

  testWidgets('from a stop, both sheets close', (tester) async {
    await _open(tester, now: emptyDay);
    final edit = showStopSheet(
      tester.element(find.byType(PoolScreen)),
      data: tripData,
      item: items[2],
      part: DayPart.evening,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('פרטי המקום וניווט'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('הצגה במפה'));
    await tester.pumpAndSettle();
    expect(find.byType(PlaceSheet), findsNothing);
    expect(find.byType(StopSheet), findsNothing);
    expect(await edit, isNull);
    expect(_selectedId, 'p3');
  });

  testWidgets('a place without a location has no map button', (tester) async {
    await _open(tester, now: emptyDay);
    await tester.tap(find.text('השוק הגדול'));
    await tester.pumpAndSettle();
    expect(find.text('הצגה במפה'), findsNothing);
  });
}
