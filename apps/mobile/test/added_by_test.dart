import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/checklist/checklist_screen.dart';
import 'package:trips/src/data/checklist.dart';
import 'package:trips/src/data/expenses.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/place/mini_map.dart';
import 'package:trips/src/place/place_sheet.dart';
import 'package:trips/src/pool/pool_screen.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/today/today_screen.dart';
import 'package:trips/src/travelers/added_by.dart';
import 'package:trips/src/travelers/traveler_faces.dart';

import 'helpers.dart';

final _db = SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false));

final _both = [
  const Member(userId: 'u1', displayName: 'שחר'),
  // Left the trip: what they added keeps their face.
  Member(userId: 'u2', displayName: 'נועה', removedAt: DateTime(2027)),
];

final _data = TripData(
  trip: trip,
  places: [
    Place(id: 'a', name: 'סצ׳ני', category: PlaceCategory.baths, lat: 47.5, lng: 19, addedBy: 'u2', addedAt: DateTime(2026, 12, 12, 12)),
    const Place(id: 'b', name: 'השוק הגדול', category: PlaceCategory.market, lat: 47.5, lng: 19, addedBy: 'u1'),
    const Place(id: 'c', name: 'רודאש', category: PlaceCategory.baths, lat: 47.5, lng: 19),
  ],
  items: [
    ItineraryItem(id: 'i1', day: trip.startDate, sortOrder: 1, kind: 'place', placeId: 'a', startTime: '09:30', addedBy: 'u2'),
    ItineraryItem(id: 'i2', day: trip.startDate, sortOrder: 2, kind: 'note', title: 'מתנות לילדים', startTime: '14:00', addedBy: 'u1'),
    ItineraryItem(id: 'i3', day: trip.startDate, sortOrder: 3, kind: 'place', placeId: 'c', startTime: '19:30'),
  ],
);

const _list = Checklist(
  items: [
    ChecklistItem(id: 't1', kind: ChecklistKind.task, section: ChecklistSection.documents, title: 'ביטוח נסיעות', addedBy: 'u1', assignee: 'u1'),
    ChecklistItem(id: 't2', kind: ChecklistKind.task, section: ChecklistSection.documents, title: 'דרכון בתוקף', addedBy: 'u2', perPerson: true),
    ChecklistItem(id: 't3', kind: ChecklistKind.task, section: ChecklistSection.documents, title: 'רישיון נהיגה'),
  ],
  checks: [],
);

Widget _app(Widget child, {List<Member>? members}) => ProviderScope(
  overrides: [
    supabaseProvider.overrideWithValue(_db),
    tripDataProvider.overrideWith((ref, id) async => _data),
    checklistProvider.overrideWith((ref, id) async => _list),
    membersProvider.overrideWith((ref, id) async => members ?? _both),
    meProvider.overrideWithValue('u1'),
    miniMapProvider.overrideWithValue((lat, lng) => const ColoredBox(color: Color(0xFFEEF0E6))),
  ],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    locale: const Locale('he'),
    supportedLocales: const [Locale('he')],
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: child,
  ),
);

void main() {
  setUpAll(() async {
    final loader = FontLoader('Rubik');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      loader.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
    }
    await loader.load();
    await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  Future<void> show(WidgetTester tester, Widget app) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  /// The names on the marks shown, in order.
  List<String?> faces(WidgetTester tester) => [
    for (final f in tester.widgetList<TravelerFace>(
      find.descendant(of: find.byType(AddedByMark), matching: find.byType(TravelerFace)),
    ))
      f.name,
  ];

  test('rows say who added them, and moving a stop keeps it', () {
    final row = {'id': 'x', 'name': 'n', 'title': 't', 'created_by': 'u2', 'created_at': '2026-12-23T10:00:00+00:00'};
    expect(Place.fromJson(row).addedBy, 'u2');
    final stop = ItineraryItem.fromJson({...row, 'day': '2027-03-13', 'sort_order': 1, 'kind': 'note'});
    expect(stop.copyWith(day: DateTime(2027, 3, 14)).addedBy, 'u2');
    expect(ChecklistItem.fromJson(row).addedBy, 'u2');
    for (final columns in [Place.columns, ItineraryItem.columns, Stay.columns, ChecklistItem.columns]) {
      expect(columns, contains('created_by'));
    }
    expect(TripDocument.columns, contains('uploaded_by'));
    // A copy kept offline from before.
    expect(Place.fromJson({'id': 'x', 'name': 'n'}).addedBy, isNull);
  });

  testWidgets('a day shows a face on each stop and note, and none when it is not known', (tester) async {
    await show(tester, _app(TodayScreen(tripId: 't1', now: DateTime(2027, 1, 1))));
    expect(faces(tester), ['נועה', 'שחר']);
    expect(find.bySemanticsLabel(RegExp('הוסף על ידי נועה')), findsOneWidget);
  });

  testWidgets('the pool shows them too', (tester) async {
    await show(tester, _app(const PoolScreen(tripId: 't1')));
    expect(faces(tester), ['נועה', 'שחר']);
  });

  testWidgets('the checklist shows them next to who does the task', (tester) async {
    await show(tester, _app(const ChecklistScreen(tripId: 't1')));
    expect(faces(tester), ['שחר', 'נועה']);
  });

  testWidgets('a trip with one traveler shows no faces', (tester) async {
    await show(tester, _app(const PoolScreen(tripId: 't1'), members: [_both.first]));
    expect(faces(tester), isEmpty);
  });

  testWidgets('place details name who added it, and when', (tester) async {
    await show(tester, _app(const Scaffold(body: PlaceSheet(tripId: 't1', placeId: 'a'))));
    expect(find.text('הוסף על ידי נועה'), findsOneWidget);
    expect(find.text('12.12'), findsOneWidget);
  });
}
