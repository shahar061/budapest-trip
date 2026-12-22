import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/add/add_to_day_sheet.dart';
import 'package:trips/src/data/cover.dart';
import 'package:trips/src/data/live_sync.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/trip_actions.dart';
import 'package:trips/src/home/late.dart' show StopChange;
import 'package:trips/src/router.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/today/day_edit.dart';

import 'helpers.dart';

final _client = SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false));
final _day = DateTime(2027, 3, 14);

ItineraryItem _stop(String id, double order, {String? start, int? minutes, DayPart? part, String? place, DateTime? day}) => ItineraryItem(
  id: id,
  day: day ?? _day,
  sortOrder: order,
  kind: 'place',
  placeId: place,
  title: place == null ? id : null,
  startTime: start,
  durationMinutes: minutes,
  details: part == null ? const {} : {'day_part': part.name},
);

/// Keeps the schedule in memory, so what is written is what is read back.
class _Actions extends TripActions {
  _Actions(this.items) : super(_client);

  List<ItineraryItem> items;
  final written = <List<StopChange>>[];
  final removed = <String>[];
  final parts = <DayPart?>[];
  bool fails = false;

  @override
  Future<void> retimeStops(List<StopChange> changes) async {
    if (fails) throw Exception('no connection');
    written.add(changes);
    final by = {for (final c in changes) c.id: c.to};
    items = [
      for (final i in items)
        if (by[i.id] case final to?)
          ItineraryItem(
            id: i.id,
            day: to.containsKey('day') ? DateTime.parse(to['day']! as String) : i.day,
            sortOrder: to['sort_order'] as double? ?? i.sortOrder,
            kind: i.kind,
            placeId: i.placeId,
            title: i.title,
            startTime: to.containsKey('start_time') ? to['start_time'] as String? : i.startTime,
            durationMinutes: to.containsKey('duration_minutes') ? to['duration_minutes'] as int? : i.durationMinutes,
            details: to['details'] as Map<String, dynamic>? ?? i.details,
          )
        else
          i,
    ];
  }

  @override
  Future<void> removeStops(List<String> ids) async {
    removed.addAll(ids);
    items = items.where((i) => !ids.contains(i.id)).toList();
  }

  @override
  Future<List<String>> addPlacesToDay({
    required String tripId,
    required List<String> placeIds,
    required DateTime day,
    required List<double> sortOrders,
    String? startTime,
    DayPart? part,
  }) async {
    parts.add(part);
    return ['new'];
  }
}

void main() {
  List<String> ids(List<ItineraryItem> l) => [for (final i in l) i.id];
  Map<String, List<String>> shown(List<ItineraryItem> l) => {for (final e in partsOf(l).entries) e.key.name: ids(e.value)};
  ItineraryItem byId(List<ItineraryItem> l, String id) => l.firstWhere((i) => i.id == id);

  group('parts of the day', () {
    test('times decide; a stop without one is where it was put, else with the one before it', () {
      final day = [
        _stop('a', 1),
        _stop('b', 2, start: '11:59'),
        _stop('c', 3, start: '12:00'),
        _stop('d', 4),
        _stop('e', 5, part: DayPart.evening),
        _stop('f', 6, start: '17:00', part: DayPart.morning),
      ];
      expect(shown(day), {'morning': ['a', 'b'], 'noon': ['c', 'd'], 'evening': ['e', 'f']});
    });

    test('a stop without a time changes part, and the ones around it stay in theirs', () {
      final day = [_stop('a', 1), _stop('b', 2)];
      final after = dropStop(day, day[0], DayPart.evening, 0);
      expect(shown(after), {'morning': ['b'], 'noon': <String>[], 'evening': ['a']});
      final changes = changesBetween(day, after);
      expect({for (final c in changes) c.id: c.to['details']}, {'a': {'day_part': 'evening'}, 'b': {'day_part': 'morning'}});
      expect(changes.every((c) => !c.to.containsKey('start_time')), isTrue);
    });

    test('a timed stop gets a time that fits where it lands', () {
      final day = [_stop('a', 1, start: '11:00', minutes: 90), _stop('b', 2, start: '13:00', minutes: 100), _stop('c', 3, start: '19:30', minutes: 60)];
      // An empty stretch: when the part starts.
      expect(byId(dropStop(day, day[0], DayPart.evening, 0), 'a').startTime, '17:00');
      // After another stop: when that one ends, to the quarter hour.
      expect(byId(dropStop(day, day[0], DayPart.noon, 1), 'a').startTime, '14:45');
      // Before one that starts right at the part's start: early enough to be done by then.
      expect(byId(dropStop(day, day[2], DayPart.noon, 0), 'c').startTime, '12:30');
      // A time that already fits stays.
      expect(byId(dropStop(day, day[1], DayPart.noon, 0), 'b').startTime, '13:00');
    });

    test('moving writes one stop when the orders allow, and the whole day when they do not', () {
      final fine = [_stop('a', 1000, start: '09:00'), _stop('b', 2000, start: '10:00'), _stop('c', 3000, start: '20:00')];
      expect(changesBetween(fine, dropStop(fine, fine[2], DayPart.morning, 1)).map((c) => c.id), ['c']);
      final mixed = [_stop('late', 1, start: '20:00'), _stop('early', 2, start: '09:00'), _stop('x', 3, start: '21:00')];
      final after = dropStop(mixed, mixed[2], DayPart.noon, 0);
      expect(ids(after), ['early', 'x', 'late']);
      expect([for (final i in after) i.sortOrder], [1000, 2000, 3000]);
    });

    test('a new time puts the stop in order; another day takes it over', () {
      final day = [_stop('a', 1000, start: '09:00'), _stop('b', 2000, start: '10:00'), _stop('c', 3000)];
      final timed = placeStop(day, day[2].copyWith(startTime: () => '09:30'), DayPart.morning);
      expect(ids(inOrder(timed)), ['a', 'c', 'b']);
      final longer = placeStop(day, day[0].copyWith(durationMinutes: () => 30), DayPart.morning);
      expect(changesBetween(day, longer).firstWhere((c) => c.id == 'a').to['duration_minutes'], 30);
      expect(ids(inOrder(longer)), ['a', 'b', 'c']);
      final other = _stop('z', 5, start: '18:00');
      final there = placeStop(day, other, DayPart.evening);
      expect(ids(inOrder(there)), ['a', 'b', 'c', 'z']);
    });
  });

  group('on לו״ז', () {
    late _Actions actions;
    setUpAll(() async {
      final rubik = FontLoader('Rubik');
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
        rubik.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
      }
      await rubik.load();
      await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    });
    setUp(
      () => actions = _Actions([
        _stop('bakery', 1000, place: 'p1'),
        _stop('hall', 2000, place: 'p4', start: '11:00', minutes: 60),
        _stop('bar', 3000, place: 'p3', start: '20:00', minutes: 60),
      ]),
    );

    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390 * 3, 1000 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          supabaseProvider.overrideWithValue(_client),
          tripDataProvider.overrideWith((ref, id) async => TripData(trip: trip, places: places, items: actions.items)),
          coverPhotoProvider.overrideWith((ref, id) async => null),
          tripActionsProvider.overrideWithValue(actions),
          tripLiveProvider.overrideWith((ref, id) {}),
        ],
        child: MaterialApp.router(
          theme: buildTheme(),
          locale: const Locale('he'),
          supportedLocales: const [Locale('he')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: buildRouter(signedIn: () => true, initialLocation: '/t/t1/today'),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('14'));
      await tester.pumpAndSettle();
    }

    double y(WidgetTester tester, String text) => tester.getCenter(find.text(text)).dy;

    /// Drags the [n]th stop's dots by [dy], and stops before letting go.
    Future<TestGesture> lift(WidgetTester tester, int n, double dy) async {
      final g = await tester.startGesture(tester.getCenter(find.byIcon(Icons.drag_indicator_rounded).at(n)));
      await tester.pump(const Duration(milliseconds: 50));
      for (var i = 0; i < 10; i++) {
        await g.moveBy(Offset(0, dy / 10));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(const Duration(milliseconds: 400));
      return g;
    }

    testWidgets('dragging to another part gives a new time, with undo', (tester) async {
      await open(tester);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/day_parts.png'));
      final g = await lift(tester, 1, y(tester, 'ערב') - y(tester, 'השוק הגדול') - 40);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/day_dragging.png'));
      await g.up();
      await tester.pumpAndSettle();
      expect(byId(actions.items, 'hall').startTime, '17:00');
      expect(find.text('השוק הגדול ב־17:00'), findsOneWidget);
      expect(y(tester, 'השוק הגדול'), inExclusiveRange(y(tester, 'ערב'), y(tester, 'סימפלה קרט')));

      await tester.tap(find.text('ביטול'));
      await tester.pumpAndSettle();
      expect(byId(actions.items, 'hall').startTime, '11:00');
      expect(y(tester, 'השוק הגדול'), lessThan(y(tester, 'צהריים')));
    });

    testWidgets('putting a stop back where it was saves nothing', (tester) async {
      await open(tester);
      final g = await lift(tester, 1, 12);
      await g.up();
      await tester.pumpAndSettle();
      expect(actions.written, isEmpty);
    });

    testWidgets('a move that was not saved goes back and says so', (tester) async {
      await open(tester);
      actions.fails = true;
      final g = await lift(tester, 1, y(tester, 'ערב') - y(tester, 'השוק הגדול') - 40);
      await g.up();
      await tester.pumpAndSettle();
      expect(find.text('זה לא נשמר. בדקו את החיבור ונסו שוב.'), findsOneWidget);
      expect(y(tester, 'השוק הגדול'), lessThan(y(tester, 'צהריים')));
    });

    testWidgets('the sheet sets a time and a length', (tester) async {
      await open(tester);
      await tester.tap(find.text('מצודת הדייגים'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/stop_sheet.png'));
      await tester.tap(find.byIcon(Icons.add_rounded).last);
      await tester.pump();
      expect(find.text('09:00'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add_rounded).last);
      await tester.pump();
      await tester.tap(find.text('שעה וחצי'));
      await tester.pump();
      await tester.tap(find.text('שמירה'));
      await tester.pumpAndSettle();
      final bakery = byId(actions.items, 'bakery');
      expect((bakery.startTime, bakery.durationMinutes), ('09:15', 90));
    });

    testWidgets('the sheet moves a stop to another day', (tester) async {
      await open(tester);
      await tester.tap(find.text('השוק הגדול'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('יום 3 · 15.3'));
      await tester.pump();
      await tester.tap(find.text('שמירה'));
      await tester.pumpAndSettle();
      expect(byId(actions.items, 'hall').day, DateTime(2027, 3, 15));
      expect(byId(actions.items, 'hall').startTime, '11:00');
      expect(find.text('השוק הגדול'), findsNothing);
      expect(find.text('השוק הגדול עבר ליום 3'), findsOneWidget);
    });

    testWidgets('removing hides the stop, and really removes it once undo has passed', (tester) async {
      await open(tester);
      Future<void> remove() async {
        await tester.tap(find.text('השוק הגדול'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('הסרה מהיום'));
        await tester.pumpAndSettle();
      }

      await remove();
      expect(find.text('השוק הגדול'), findsNothing);
      await tester.tap(find.text('ביטול'));
      await tester.pumpAndSettle();
      expect(find.text('השוק הגדול'), findsOneWidget);
      expect(actions.removed, isEmpty);

      await remove();
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(actions.removed, ['hall']);
      expect(find.text('השוק הגדול'), findsNothing);
    });

    testWidgets('an empty part adds into that part', (tester) async {
      actions.items = [actions.items[0], actions.items[2]];
      await open(tester);
      await tester.tap(find.text('פנוי. גררו לכאן או הוסיפו מקום'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(AddToDaySheet), matching: find.text('השוק הגדול')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('הוספת מקום אחד'));
      await tester.pumpAndSettle();
      expect(actions.parts, [DayPart.noon]);
    });
  });
}
