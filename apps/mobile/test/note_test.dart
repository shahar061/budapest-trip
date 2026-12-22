import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/trip_actions.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/timeline/note_sheet.dart';
import 'package:trips/src/timeline/timeline_screen.dart';
import 'package:trips/src/today/today_screen.dart';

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

typedef _Saved = ({String? id, String title, DateTime day, double sortOrder, String? start, int? minutes, String? notes});

class _FakeActions extends TripActions {
  _FakeActions({this.fails = false}) : super(_db);

  final bool fails;
  final saved = <_Saved>[];
  final deleted = <String>[];

  @override
  Future<void> saveNote({
    required String tripId,
    String? id,
    required String title,
    required DateTime day,
    required double sortOrder,
    String? startTime,
    int? durationMinutes,
    String? notes,
  }) async {
    if (fails) throw Exception('offline');
    saved.add((id: id, title: title, day: day, sortOrder: sortOrder, start: startTime, minutes: durationMinutes, notes: notes));
  }

  @override
  Future<void> deleteNote(String id) async => deleted.add(id);
}

final _day = DateTime(2027, 3, 14);

/// Between i1 (09:30, order 1) and i2 (13:30, order 2).
final _note = ItineraryItem(
  id: 'n1',
  day: _day,
  sortOrder: 1.5,
  kind: 'note',
  title: 'שופינג באזור Váci utca',
  startTime: '11:00',
  durationMinutes: 120,
  notes: 'מתנות להורים',
);

final _data = TripData(trip: trip, places: places, items: [...items, _note]);

Widget _app(Widget child, _FakeActions actions) => ProviderScope(
  overrides: [
    supabaseProvider.overrideWithValue(_db),
    tripDataProvider.overrideWith((ref, id) async => _data),
    tripActionsProvider.overrideWithValue(actions),
  ],
  child: MaterialApp(
    theme: buildTheme(),
    locale: const Locale('he'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: child,
  ),
);

/// A page with a button that opens the sheet, so closing it has somewhere to go back to.
Widget _opener({ItineraryItem? note, String? start}) => Scaffold(
  body: Builder(
    builder: (context) => TextButton(
      onPressed: () => showNoteSheet(context, 't1', day: _day, start: start, note: note),
      child: const Text('open'),
    ),
  ),
);

Future<void> _phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

Future<void> _open(WidgetTester tester, _FakeActions actions, {ItineraryItem? note, String? start}) async {
  await _phone(tester);
  await tester.pumpWidget(_app(_opener(note: note, start: start), actions));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);

  group('where a note goes', () {
    test('by its start time, among the timed stops', () {
      expect(tripData.sortOrderAt(_day, '08:00'), lessThan(1));
      expect(tripData.sortOrderAt(_day, '10:00'), 1.5);
      expect(tripData.sortOrderAt(_day, '13:30'), 2.5); // after a stop at the same time
      expect(tripData.sortOrderAt(_day, '22:00'), greaterThan(3));
    });

    test('last without a time, or on a day with no times', () {
      expect(tripData.sortOrderAt(_day, null), greaterThan(3));
      expect(tripData.sortOrderAt(DateTime(2027, 3, 15), '10:00'), greaterThan(1));
      expect(tripData.sortOrderAt(DateTime(2027, 3, 16), '10:00'), 1000);
    });

    test('a note being moved is not its own neighbor', () {
      expect(_data.sortOrderAt(_day, '12:00', moving: 'n1'), 1.5);
    });
  });

  test('length: until after midnight is fine, backwards is not', () {
    expect(noteDuration('10:00', '13:00'), 180);
    expect(noteDuration('22:00', '01:00'), 180);
    expect(noteDuration('10:00', '10:00'), isNull);
    expect(noteDuration('13:00', '10:00'), isNull);
  });

  testWidgets('adds a note at the start it was opened with', (tester) async {
    final actions = _FakeActions();
    await _open(tester, actions, start: '10:00');
    await tester.enterText(find.byType(TextField).first, ' שופינג ');
    await tester.tap(find.text('הוספה ליום 2'));
    await tester.pumpAndSettle();
    expect(actions.saved.single, (id: null, title: 'שופינג', day: _day, sortOrder: 1.25, start: '10:00', minutes: null, notes: ''));
    expect(find.byType(NoteSheet), findsNothing);
  });

  testWidgets('needs text, and stays open when saving fails', (tester) async {
    final actions = _FakeActions(fails: true);
    await _open(tester, actions);
    await tester.tap(find.text('הוספה ליום 2'));
    await tester.pumpAndSettle();
    expect(find.text('צריך לכתוב משהו.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'שופינג');
    await tester.tap(find.text('הוספה ליום 2'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ההערה לא נשמרה'), findsOneWidget);
    expect(find.text('שופינג'), findsOneWidget);
  });

  testWidgets('editing: another day and no time', (tester) async {
    final actions = _FakeActions();
    await _open(tester, actions, note: _note);
    expect(find.text('13:00'), findsOneWidget);
    await expectLater(find.byType(NoteSheet), matchesGoldenFile('goldens/note_sheet.png'));
    await tester.tap(find.text('יום 3 · 15.3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('בלי שעה'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('שמירה'));
    await tester.pumpAndSettle();
    final s = actions.saved.single;
    expect((s.id, s.day, s.start, s.minutes, s.notes), ('n1', DateTime(2027, 3, 15), null, null, 'מתנות להורים'));
    expect(s.sortOrder, greaterThan(1));
  });

  testWidgets('a text change keeps the note in place', (tester) async {
    final actions = _FakeActions();
    await _open(tester, actions, note: _note);
    await tester.enterText(find.byType(TextField).first, 'קניות');
    await tester.tap(find.text('שמירה'));
    await tester.pumpAndSettle();
    expect((actions.saved.single.sortOrder, actions.saved.single.minutes), (1.5, 120));
  });

  testWidgets('deletes', (tester) async {
    final actions = _FakeActions();
    await _open(tester, actions, note: _note);
    await tester.tap(find.text('מחיקה'));
    await tester.pumpAndSettle();
    expect(actions.deleted, ['n1']);
    expect(find.byType(NoteSheet), findsNothing);
  });

  testWidgets('לו״ז shows the note between the stops, which keep their numbers', (tester) async {
    await _phone(tester);
    await tester.pumpWidget(_app(TodayScreen(tripId: 't1', now: DateTime(2027, 3, 1)), _FakeActions()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('14'));
    await tester.pumpAndSettle();
    expect(find.text('מתנות להורים'), findsOneWidget);
    expect(find.textContaining('11:00–13:00'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsNothing);
    await expectLater(find.byType(TodayScreen), matchesGoldenFile('goldens/today_note.png'));
    await tester.tap(find.text('מתנות להורים'));
    await tester.pumpAndSettle();
    expect(find.text('עריכת הערה'), findsOneWidget);
  });

  testWidgets('ציר זמן shows the note and opens it', (tester) async {
    await _phone(tester);
    await tester.pumpWidget(_app(TimelineScreen(tripId: 't1', now: DateTime(2027, 3, 1)), _FakeActions()));
    await tester.pumpAndSettle();
    await expectLater(find.byType(TimelineScreen), matchesGoldenFile('goldens/timeline_note.png'));
    await tester.tap(find.text('מתנות להורים'));
    await tester.pumpAndSettle();
    expect(find.text('עריכת הערה'), findsOneWidget);
  });
}
