import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/add/add_place_sheet.dart';
import 'package:trips/src/add/add_to_day_sheet.dart';
import 'package:trips/src/data/cover.dart';
import 'package:trips/src/data/live_sync.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/trip_actions.dart';
import 'package:trips/src/router.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/timeline/note_sheet.dart';
import 'package:trips/src/today/today_screen.dart';

import 'helpers.dart';

final _client = SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false));

/// Records the writes instead of sending them.
class _Actions extends TripActions {
  _Actions() : super(_client);

  final added = <({List<String> ids, DateTime day, List<double> orders, String? start})>[];
  final removed = <String>[];

  @override
  Future<List<String>> addPlacesToDay({
    required String tripId,
    required List<String> placeIds,
    required DateTime day,
    required List<double> sortOrders,
    String? startTime,
    DayPart? part,
  }) async {
    added.add((ids: [...placeIds], day: day, orders: sortOrders, start: startTime));
    return [for (final id in placeIds) 'new-$id'];
  }

  @override
  Future<void> removeStops(List<String> ids) async => removed.addAll(ids);
}

void main() {
  late _Actions actions;
  setUp(() => actions = _Actions());
  setUpAll(() async {
    final rubik = FontLoader('Rubik');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      rubik.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
    }
    await rubik.load();
    await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  /// The whole trip shell, on [path], so the bottom bar and the buttons share a screen as in the app.
  Future<void> open(WidgetTester tester, String path) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        supabaseProvider.overrideWithValue(_client),
        tripDataProvider.overrideWith((ref, id) async => tripData),
        coverPhotoProvider.overrideWith((ref, id) async => null),
        tripActionsProvider.overrideWithValue(actions),
        tripLiveProvider.overrideWith((ref, id) {}),
      ],
      child: MaterialApp.router(
        theme: buildTheme(),
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: buildRouter(signedIn: () => true, initialLocation: '/t/t1/$path'),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> day2(WidgetTester tester) async {
    await open(tester, 'today');
    await tester.tap(find.text('14'));
    await tester.pumpAndSettle();
  }

  Finder inSheet(String text) => find.descendant(of: find.byType(AddToDaySheet), matching: find.text(text));

  ItineraryItem stop(String? start, int? minutes) =>
      ItineraryItem(id: 'x', day: DateTime(2027, 3, 14), sortOrder: 1, kind: 'place', startTime: start, durationMinutes: minutes);

  test('a gap needs both times, a known duration and at least 45 minutes', () {
    final gap = gapBetween(stop('12:00', 90), stop('17:00', null));
    expect((gap?.start, gap?.end), (13 * 60 + 30, 17 * 60));
    expect(gap?.from(13 * 60)?.start, 13 * 60 + 30);
    expect(gap?.from(14 * 60 + 5)?.start, 14 * 60 + 15);
    expect(gap?.from(16 * 60 + 20), isNull);
    expect(gapBetween(stop('12:00', null), stop('17:00', null)), isNull);
    expect(gapBetween(stop('12:00', 90), stop(null, null)), isNull);
    expect(gapBetween(stop('12:00', 90), stop('14:00', null)), isNull);
    expect(gapBetween(stop('12:00', 90), stop('11:00', null)), isNull);
  });

  testWidgets('the day button adds the picked places at the end of the day shown, with undo', (tester) async {
    await day2(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/day_add_buttons.png'));
    await tester.tap(find.text('הוספה ליום 2'));
    await tester.pumpAndSettle();
    // Not on any day yet, so it comes before places that are.
    expect(tester.getTopLeft(inSheet('השוק הגדול')).dy, lessThan(tester.getTopLeft(inSheet('סימפלה קרט')).dy));

    await tester.tap(inSheet('השוק הגדול'));
    await tester.tap(inSheet('סימפלה קרט'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('הוספת 2 מקומות'));
    await tester.pumpAndSettle();

    final add = actions.added.single;
    expect(add.ids, ['p4', 'p3']);
    expect(add.day, DateTime(2027, 3, 14));
    expect(add.orders, [1003, 2003]);
    expect(add.start, isNull);
    expect(find.text('2 מקומות נוספו ליום 2'), findsOneWidget);
    // The bar and the button don't cover each other.
    expect(tester.getRect(find.text('2 מקומות נוספו ליום 2')).overlaps(tester.getRect(find.text('הוספה ליום 2'))), isFalse);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/day_added.png'));

    await tester.tap(find.text('ביטול'));
    await tester.pumpAndSettle();
    expect(actions.removed, ['new-p4', 'new-p3']);
  });

  testWidgets('from a gap, one place takes its start time and goes between its stops', (tester) async {
    await day2(tester);
    await tester.scrollUntilVisible(find.text('פנוי 11:00 עד 13:30'), 100, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('פנוי 11:00 עד 13:30'));
    await tester.pumpAndSettle();
    expect(find.text('יום ראשון · 14.3 · החל מ־11:00'), findsOneWidget);
    await tester.tap(inSheet('השוק הגדול'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/add_to_day_sheet.png'));
    await tester.tap(find.text('הוספת מקום אחד'));
    await tester.pumpAndSettle();
    expect(actions.added.single.orders, [1.5]);
    expect(actions.added.single.start, '11:00');
  });

  testWidgets('several places in a gap keep their order and take no time', (tester) async {
    await day2(tester);
    await tester.scrollUntilVisible(find.text('פנוי 11:00 עד 13:30'), 100, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('פנוי 11:00 עד 13:30'));
    await tester.pumpAndSettle();
    await tester.tap(inSheet('השוק הגדול'));
    await tester.tap(inSheet('סימפלה קרט'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('הוספת 2 מקומות'));
    await tester.pumpAndSettle();
    final add = actions.added.single;
    expect(add.orders.first, inExclusiveRange(1, add.orders.last));
    expect(add.orders.last, lessThan(2));
    expect(add.start, isNull);
  });

  testWidgets('a gap that has passed today is not offered', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 1600 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        supabaseProvider.overrideWithValue(_client),
        tripDataProvider.overrideWith((ref, id) async => tripData),
        coverPhotoProvider.overrideWith((ref, id) async => null),
      ],
      child: MaterialApp(
        theme: buildTheme(),
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: TodayScreen(tripId: 't1', now: DateTime(2027, 3, 14, 14)),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('פנוי 11:00 עד 13:30'), findsNothing);
    expect(find.text('פנוי 15:30 עד 20:00'), findsOneWidget);
  });

  testWidgets('a new place starts out set for the day', (tester) async {
    await day2(tester);
    await tester.tap(find.text('הוספה ליום 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('מקום חדש'));
    await tester.pumpAndSettle();
    expect(tester.widget<AddPlaceSheet>(find.byType(AddPlaceSheet)).day, DateTime(2027, 3, 14));
  });

  testWidgets('a note from a gap starts out at the free time', (tester) async {
    await day2(tester);
    await tester.scrollUntilVisible(find.text('פנוי 11:00 עד 13:30'), 100, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('פנוי 11:00 עד 13:30'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('הערה חופשית'));
    await tester.pumpAndSettle();
    final sheet = tester.widget<NoteSheet>(find.byType(NoteSheet));
    expect((sheet.day, sheet.start, sheet.note), (DateTime(2027, 3, 14), '11:00', null));
    await expectLater(find.byType(NoteSheet), matchesGoldenFile('goldens/note_from_gap.png'));
  });

  testWidgets('the pool button adds to the pool, and steps aside for the keyboard', (tester) async {
    await open(tester, 'pool');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/pool_add_button.png'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();
    expect(find.text('הוספה למאגר'), findsNothing);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tap(find.text('הוספה למאגר'));
    await tester.pumpAndSettle();
    expect(find.text('מקום חדש'), findsOneWidget);
    expect(find.text('לינק מטיקטוק, אינסטגרם או כתבה'), findsOneWidget);
  });
}
