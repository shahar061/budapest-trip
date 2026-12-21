import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/checklist/before_trip_card.dart';
import 'package:trips/src/checklist/checklist_screen.dart';
import 'package:trips/src/checklist/checklist_sheets.dart';
import 'package:trips/src/data/checklist.dart';
import 'package:trips/src/data/checklist_ideas.dart';
import 'package:trips/src/data/expenses.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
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

final _trip = Trip(
  id: 't1',
  name: 'בודפשט בחורף',
  startDate: DateTime(2027, 1, 15),
  endDate: DateTime(2027, 1, 19),
  destination: 'בודפשט',
  localCurrency: 'HUF',
  homeCurrency: 'ILS',
);

const _members = [Member(userId: 'u1', displayName: 'שחר לוי'), Member(userId: 'u2', displayName: 'נועה')];

ChecklistItem _task(String id, ChecklistSection s, String title, {int? due, String? assignee, bool perPerson = false, String? auto}) =>
    ChecklistItem(id: id, kind: ChecklistKind.task, section: s, title: title, dueDaysBefore: due, assignee: assignee, perPerson: perPerson, auto: auto);

ChecklistItem _pack(String id, ChecklistSection s, String title) =>
    ChecklistItem(id: id, kind: ChecklistKind.pack, section: s, title: title, perPerson: true);

final _items = [
  _task('pass', ChecklistSection.documents, 'דרכון בתוקף', due: 60, perPerson: true),
  _task('ins', ChecklistSection.documents, 'ביטוח נסיעות', due: 7, assignee: 'u2'),
  _task('checkin', ChecklistSection.documents, 'צ׳ק-אין לטיסה', due: 1, assignee: 'u1'),
  _task('flight', ChecklistSection.bookings, 'טיסות הלוך וחזור', due: 60, assignee: 'u1'),
  _task('hotel', ChecklistSection.bookings, 'מלון לכל הלילות', due: 30, auto: 'stays'),
  _task('huf', ChecklistSection.money, 'להזמין מזומן (HUF)', due: 5, assignee: 'u2'),
  _task('plants', ChecklistSection.home, 'מישהו שישקה את העציצים', due: 7),
  _pack('p1', ChecklistSection.essentials, 'דרכון'),
  _pack('p2', ChecklistSection.essentials, 'מתאם חשמל לשקע C/F'),
  _pack('p3', ChecklistSection.clothes, 'מעיל חם'),
  _pack('p4', ChecklistSection.clothes, 'בגד ים וכפכפים למרחצאות'),
];

final _checks = const [
  ChecklistCheck(itemId: 'pass', userId: 'u1'),
  ChecklistCheck(itemId: 'flight', userId: 'u1'),
  ChecklistCheck(itemId: 'p1', userId: 'u1'),
  ChecklistCheck(itemId: 'p3', userId: 'u1'),
  ChecklistCheck(itemId: 'p1', userId: 'u2'),
];

final _list = Checklist(items: _items, checks: _checks, hasHotel: true);

Widget _app(Widget child, {Checklist? list}) => ProviderScope(
  overrides: [
    supabaseProvider.overrideWithValue(SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false))),
    tripDataProvider.overrideWith((ref, id) async => TripData(trip: _trip, places: places, items: const [])),
    checklistProvider.overrideWith((ref, id) async => list ?? _list),
    membersProvider.overrideWith((ref, id) async => _members),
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

  group('rules', () {
    test('a shared task is done by anyone, a per-person one by each', () {
      final pass = _items.first;
      expect(_list.isDoneFor(pass, 'u1'), isTrue);
      expect(_list.isDoneFor(pass, 'u2'), isFalse);
      expect(_list.isDoneFor(_items[3], 'u2'), isTrue); // flight, ticked by u1
    });

    test('the hotel task ticks itself once there is a hotel', () {
      final hotel = _items[4];
      expect(_list.isAuto(hotel), isTrue);
      expect(_list.withHotel(false).isDoneFor(hotel, 'u1'), isFalse);
    });

    test('progress counts every task and my own packing', () {
      expect(_list.progressOf('u1', ChecklistKind.task), (done: 3, total: 7));
      expect(_list.progressOf('u1', ChecklistKind.pack), (done: 2, total: 4));
      expect(_list.progressOf('u2', ChecklistKind.pack), (done: 1, total: 4));
    });

    test('next up is the open task with the nearest deadline', () {
      expect(_list.nextUp('u1')?.id, 'ins');
    });

    test('deadlines move with the trip', () {
      expect(_items[1].dueOn(_trip), DateTime(2027, 1, 8));
      expect(dueLabel(7), 'שבוע לפני');
      expect(dueLabel(5), '5 ימים לפני');
    });

    test('rows read from the database', () {
      final i = ChecklistItem.fromJson({
        'id': 'x',
        'kind': 'pack',
        'section': 'clothes',
        'title': 'מעיל',
        'per_person': true,
        'due_days_before': null,
      });
      expect(i.kind, ChecklistKind.pack);
      expect(i.section, ChecklistSection.clothes);
      expect(i.perPerson, isTrue);
    });
  });

  group('ideas', () {
    test('fit Budapest in January', () {
      final titles = checklistIdeas(_trip.copyForTest(countryCodes: ['HU'])).map((d) => d.title).toList();
      expect(titles, contains('להזמין מזומן (HUF)'));
      expect(titles, contains('מתאם חשמל לשקע C/F'));
      expect(titles, contains('מעיל חם'));
      expect(titles, contains('בגד ים וכפכפים למרחצאות'));
      expect(titles, isNot(contains('כובע ומשקפי שמש')));
    });

    test('a trip at home skips passports and adapters', () {
      final titles = checklistIdeas(_trip.copyForTest(countryCodes: ['IL'], localCurrency: 'ILS')).map((d) => d.title).toList();
      expect(titles, isNot(contains('דרכון')));
      expect(titles.where((t) => t.startsWith('מתאם')), isEmpty);
      expect(titles.where((t) => t.startsWith('להזמין מזומן')), isEmpty);
    });
  });

  group('screen', () {
    testWidgets('tasks by topic', (tester) async {
      await phone(tester);
      await tester.pumpWidget(_app(ChecklistScreen(tripId: 't1', now: DateTime(2026, 12, 21))));
      await tester.pumpAndSettle();
      expect(find.text('עוד 25 ימים'), findsOneWidget);
      expect(find.text('משימות 3/7'), findsOneWidget);
      expect(find.text('בוצע · אני'), findsOneWidget);
      expect(find.text('סומן לבד: יש מלון בלינה'), findsOneWidget);
      expect(find.text('עד 8.1 · שבוע לפני · נועה'), findsOneWidget);
      await expectLater(find.byType(ChecklistScreen), matchesGoldenFile('goldens/checklist_tasks.png'));

      await tester.tap(find.text('פתוחות'));
      await tester.pumpAndSettle();
      expect(find.text('טיסות הלוך וחזור'), findsNothing);
      expect(find.text('ביטוח נסיעות'), findsOneWidget);
    });

    testWidgets('everyone packs their own', (tester) async {
      await phone(tester);
      await tester.pumpWidget(_app(ChecklistScreen(tripId: 't1', now: DateTime(2026, 12, 21), startOnPacking: true)));
      await tester.pumpAndSettle();
      expect(find.text('ארוזים 2/4'), findsOneWidget);
      expect(find.text('ארוזים 1/4'), findsOneWidget);
      await expectLater(find.byType(ChecklistScreen), matchesGoldenFile('goldens/checklist_packing.png'));

      await tester.tap(find.text('נועה'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('מעיל חם'));
      await tester.pump();
      expect(find.text('כל אחד מסמן רק את מה שהוא ארז'), findsOneWidget);
    });

    testWidgets('an empty list offers the starter list', (tester) async {
      await phone(tester);
      await tester.pumpWidget(_app(ChecklistScreen(tripId: 't1', now: DateTime(2026, 12, 21)), list: const Checklist(items: [], checks: [])));
      await tester.pumpAndSettle();
      await tester.tap(find.text('רשימה מוכנה'));
      await tester.pumpAndSettle();
      expect(find.text('רעיונות לרשימה'), findsOneWidget);
      expect(find.textContaining('הוספת '), findsOneWidget);
    });

    testWidgets('the task form', (tester) async {
      await phone(tester);
      await tester.pumpWidget(
        _app(Scaffold(body: ChecklistItemSheet(tripId: 't1', kind: ChecklistKind.task, members: _members, nextSort: 0, item: _items[1]))),
      );
      await tester.pumpAndSettle();
      expect(find.text('עריכת משימה'), findsOneWidget);
      expect(find.text('מחיקה מהרשימה'), findsOneWidget);
      await expectLater(find.byType(ChecklistItemSheet), matchesGoldenFile('goldens/checklist_item_sheet.png'));
    });

    testWidgets('the card on לו״ז until the trip starts', (tester) async {
      await phone(tester);
      await tester.pumpWidget(_app(Scaffold(body: BeforeTripCard(trip: _trip, now: DateTime(2026, 12, 21)))));
      await tester.pumpAndSettle();
      expect(find.text('3 מתוך 7'), findsOneWidget);
      expect(find.text('הבא בתור: ביטוח נסיעות · עד 8.1 · נועה'), findsOneWidget);

      await tester.pumpWidget(_app(Scaffold(body: BeforeTripCard(trip: _trip, now: DateTime(2027, 1, 16)))));
      await tester.pumpAndSettle();
      expect(find.text('לפני הטיול'), findsNothing);
    });
  });
}

extension on Trip {
  Trip copyForTest({List<String>? countryCodes, String? localCurrency}) => Trip(
    id: id,
    name: name,
    startDate: startDate,
    endDate: endDate,
    destination: destination,
    localCurrency: localCurrency ?? this.localCurrency,
    homeCurrency: homeCurrency,
    countryCodes: countryCodes ?? this.countryCodes,
  );
}
