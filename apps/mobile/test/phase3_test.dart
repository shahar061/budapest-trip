import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/documents.dart';
import 'package:trips/src/data/expenses.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/money.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/documents/documents_screen.dart';
import 'package:trips/src/expenses/expense_sheet.dart';
import 'package:trips/src/expenses/expenses_screen.dart';
import 'package:trips/src/share/share_intake.dart';
import 'package:trips/src/share/share_screen.dart';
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

final _hufTrip = Trip(
  id: 't1',
  name: 'בודפשט עם מיכל',
  startDate: DateTime(2027, 3, 13),
  endDate: DateTime(2027, 3, 17),
  destination: 'בודפשט',
  localCurrency: 'HUF',
  homeCurrency: 'ILS',
);
final _data = TripData(trip: _hufTrip, places: places, items: items);

Expense _e(String id, double amount, String currency, double rate, ExpenseCategory c, String payer, int day,
        {String? description, bool shared = true, String? item}) =>
    Expense(
      id: id,
      amount: amount,
      currency: currency,
      rateToHome: rate,
      category: c,
      paidBy: payer,
      spentOn: DateTime(2027, 3, day),
      isShared: shared,
      createdAt: DateTime(2027, 3, day, 10, int.parse(id.substring(1))),
      description: description,
      itineraryItemId: item,
    );

final _expenses = [
  _e('e1', 12500, 'HUF', 0.0101, ExpenseCategory.food, 'u1', 14, description: 'ארוחת ערב בסימפלה', item: 'i3'),
  _e('e2', 8800, 'HUF', 0.0101, ExpenseCategory.attractions, 'u2', 14, description: 'כרטיסים לסצ׳ני'),
  _e('e3', 4.5, 'EUR', 3.95, ExpenseCategory.food, 'u1', 14, description: 'קפה ועוגה'),
  _e('e4', 3000, 'HUF', 0.0102, ExpenseCategory.transport, 'u2', 13, description: 'כרטיס תחבורה ל־72 שעות'),
  _e('e5', 21000, 'HUF', 0.0102, ExpenseCategory.shopping, 'u1', 13, description: 'מגנטים ופפריקה', shared: false),
];
const _members = [Member(userId: 'u1', displayName: 'שחר'), Member(userId: 'u2', displayName: 'מיכל')];

final _docs = [
  TripDocument(
    id: 'd1',
    kind: DocumentKind.flight,
    title: 'טיסה הלוך · W6 2326',
    storagePath: 't1/d1.pdf',
    createdAt: DateTime(2027, 2, 1),
    mimeType: 'application/pdf',
    sizeBytes: 182000,
    relevantOn: DateTime(2027, 3, 13),
    availableOffline: true,
  ),
  TripDocument(
    id: 'd2',
    kind: DocumentKind.lodging,
    title: 'מלון אריה · אישור הזמנה',
    storagePath: 't1/d2.pdf',
    createdAt: DateTime(2027, 2, 2),
    sizeBytes: 96000,
    relevantOn: DateTime(2027, 3, 13),
  ),
  TripDocument(
    id: 'd3',
    kind: DocumentKind.ticket,
    title: 'מרחצאות סצ׳ני',
    storagePath: 't1/d3.png',
    createdAt: DateTime(2027, 2, 3),
    mimeType: 'image/png',
    relevantOn: DateTime(2027, 3, 14),
    itineraryItemId: 'i2',
    availableOffline: true,
  ),
  TripDocument(id: 'd4', kind: DocumentKind.insurance, title: 'ביטוח נסיעות', storagePath: 't1/d4.pdf', createdAt: DateTime(2027, 2, 4)),
  TripDocument(
    id: 'd5',
    kind: DocumentKind.passport,
    title: 'דרכון שחר',
    storagePath: 't1/d5.jpg',
    createdAt: DateTime(2027, 2, 5),
    isSensitive: true,
  ),
];

Widget _app(Widget child, {List overrides = const []}) => ProviderScope(
      overrides: [
        supabaseProvider.overrideWithValue(SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false))),
        tripDataProvider.overrideWith((ref, id) async => _data),
        expensesProvider.overrideWith((ref, id) async => _expenses),
        membersProvider.overrideWith((ref, id) async => _members),
        meProvider.overrideWithValue('u1'),
        documentsProvider.overrideWith((ref, id) async => _docs),
        offlineDocsProvider.overrideWith((ref, id) async => {'d1'}),
        tripsProvider.overrideWith((ref) async => [_hufTrip, Trip(id: 't2', name: 'טוקיו', startDate: DateTime(2027, 10, 1), endDate: DateTime(2027, 10, 12))]),
        ...overrides,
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

  group('money', () {
    test('formats with the currency sign and no trailing zeros', () {
      expect(formatMoney(he, 12500, 'HUF'), contains('12,500'));
      expect(formatMoney(he, 12500, 'HUF'), contains('Ft'));
      expect(formatMoney(he, 4.5, 'EUR'), contains('4.50'));
      expect(formatWhole(he, 126.25, 'ILS'), contains('126'));
      expect(formatWhole(he, 126.25, 'ILS'), isNot(contains('.')));
      final (de, pt) = (lookupAppLocalizations(const Locale('de')), lookupAppLocalizations(const Locale('pt')));
      expect(formatMoney(de, 12500, 'HUF'), '12.500\u00A0Ft');
      expect(formatMoney(de, 4.5, 'EUR'), '4,50\u00A0€');
      expect(formatMoney(pt, 4.5, 'BRL'), 'R\$\u00A04,50');
    });

    test('reads amounts as typed', () {
      expect(parseAmount('12,500'), 12500);
      expect(parseAmount(' 4.5 '), 4.5);
      expect(parseAmount('4,50'), 4.5);
      expect(parseAmount('4,5'), 4.5);
      expect(parseAmount('12.500'), 12500);
      expect(parseAmount('1.234,50'), 1234.5);
      expect(parseAmount('1,234.50'), 1234.5);
      expect(parseAmount('1.250.000'), 1250000);
      expect(parseAmount('12500'), 12500);
      expect(parseAmount('.5'), 0.5);
      expect(parseAmount('0.125'), isNull);
      expect(parseAmount('1,2,3'), isNull);
      expect(parseAmount(''), isNull);
      expect(parseAmount('0'), isNull);
      expect(parseAmount('abc'), isNull);
    });

    test('converts at the stored rate', () {
      expect(_expenses[0].home, 126.25);
      expect(_expenses[2].home, 17.78);
    });

    test('settles shared expenses only, half each', () {
      // u1 shared: 126.25 + 17.78 = 144.03; u2 shared: 88.88 + 30.60 = 119.48. Personal 214.20 is left out.
      final s = settle(_expenses, 'u1', 'u2')!;
      expect(s.from, 'u2');
      expect(s.to, 'u1');
      expect(s.amount, closeTo((144.03 - 119.48) / 2, 0.01));
      expect(settle([_expenses[0], _e('x1', 12500, 'HUF', 0.0101, ExpenseCategory.food, 'u2', 14)], 'u1', 'u2'), isNull);
    });

    test('offers the local currency, euro and home currency', () {
      expect(currencyChoices(_hufTrip), ['HUF', 'EUR', 'ILS']);
      expect(currencyChoices(_hufTrip, 'USD'), ['HUF', 'EUR', 'ILS', 'USD']);
    });
  });

  group('documents', () {
    test('mime types and sizes', () {
      expect(mimeOf('boarding pass.PDF'), 'application/pdf');
      expect(mimeOf('IMG_1.heic'), 'image/heic');
      expect(mimeOf('notes.txt'), isNull);
      expect(extOf('a.b.JPeG'), '.jpeg');
      expect(formatBytes(182000), '178KB');
      expect(formatBytes(3 * 1024 * 1024), '3.0MB');
    });
  });

  group('share', () {
    test('finds the link in shared text', () {
      expect(sharedLink('המקום הכי טוב בבודפשט! https://vm.tiktok.com/ZMabc123/ #budapest'), 'https://vm.tiktok.com/ZMabc123/');
      expect(sharedLink('Look (https://example.com/a).'), 'https://example.com/a');
      expect(sharedLink('no link here'), isNull);
    });

    test('goes to the trip open last, else the current or next one', () {
      final past = Trip(id: 'p', name: 'p', startDate: DateTime(2026, 1, 1), endDate: DateTime(2026, 1, 5));
      final now = Trip(id: 'n', name: 'n', startDate: DateTime(2027, 3, 13), endDate: DateTime(2027, 3, 17));
      final later = Trip(id: 'l', name: 'l', startDate: DateTime(2027, 9, 1), endDate: DateTime(2027, 9, 5));
      final trips = [later, now, past];
      expect(defaultShareTrip(trips, DateTime(2027, 3, 14), 'p')?.id, 'p');
      expect(defaultShareTrip(trips, DateTime(2027, 3, 14), null)?.id, 'n');
      expect(defaultShareTrip(trips, DateTime(2027, 5, 1), null)?.id, 'l');
      expect(defaultShareTrip(trips, DateTime(2028, 1, 1), null)?.id, 'l');
      expect(defaultShareTrip([past], DateTime(2028, 1, 1), null)?.id, 'p');
      expect(defaultShareTrip(const [], DateTime(2028), null), isNull);
    });
  });

  testWidgets('expenses: total, days newest first, and the summary', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(ExpensesScreen(tripId: 't1', now: DateTime(2027, 3, 14, 20))));
    await tester.pumpAndSettle();

    expect(find.textContaining('היום · יום ראשון 14.3'), findsOneWidget);
    expect(find.textContaining('אתמול'), findsOneWidget);
    expect(find.text('ארוחת ערב בסימפלה'), findsOneWidget);
    expect(find.text('אוכל · סימפלה קרט'), findsOneWidget);
    expect(find.text('יום 2 מתוך 5'), findsOneWidget);
    await expectLater(find.byType(ExpensesScreen), matchesGoldenFile('goldens/expenses.png'));

    await tester.tap(find.text('סיכום וחשבון'));
    await tester.pumpAndSettle();
    expect(find.text('מיכל מעביר/ה ל־שחר'), findsOneWidget);
    await expectLater(find.byType(SummarySheet), matchesGoldenFile('goldens/expenses_summary.png'));
  });

  testWidgets('expenses: the add form starts on today, in the local currency, paid by me', (tester) async {
    await phone(tester);
    final ledger = Ledger(data: _data, expenses: _expenses, members: _members, me: 'u1');
    await tester.pumpWidget(_app(Scaffold(body: ExpenseSheet(tripId: 't1', ledger: ledger, now: DateTime(2027, 3, 14, 20)))));
    await tester.pumpAndSettle();

    ChoiceChip chip(String label) => tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));
    expect(chip('Ft HUF').selected, isTrue);
    expect(chip('שחר').selected, isTrue);
    expect(chip('יום 2 · 14.3').selected, isTrue);
    // The day's stops can be linked.
    expect(find.text('בלי קישור ללו״ז'), findsOneWidget);

    await tester.tap(find.text('הוספה'));
    await tester.pumpAndSettle();
    expect(find.text('כתבו סכום.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '12500');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await expectLater(find.byType(ExpenseSheet), matchesGoldenFile('goldens/expense_add.png'));
  });

  testWidgets('documents: next up, groups by kind, sensitive and offline marks', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(DocumentsScreen(tripId: 't1', now: DateTime(2027, 3, 10))));
    await tester.pumpAndSettle();

    expect(find.text('הבא בתור'), findsOneWidget);
    expect(find.text('פתיחת כרטיס העלייה'), findsOneWidget);
    expect(find.text('שמור בטלפון'), findsOneWidget); // the next-up badge
    expect(find.text('דרכון שחר · מוגן'), findsOneWidget);
    expect(find.text('יום ראשון 14.3 · מרחצאות סצ׳ני'), findsOneWidget);
    await expectLater(find.byType(DocumentsScreen), matchesGoldenFile('goldens/documents.png'));

    await tester.tap(find.text('דרכון שחר · מוגן'));
    await tester.pumpAndSettle();
    expect(find.text('מסמך רגיש · הצגה'), findsOneWidget);
    await tester.tap(find.text('מסמך רגיש · הצגה'));
    await tester.pumpAndSettle();
    expect(find.text('פתיחה'), findsOneWidget);
  });

  testWidgets('share: a TikTok link goes to the trip open last', (tester) async {
    await phone(tester);
    shareInbox.value = 'המקום הכי טוב בבודפשט! https://vm.tiktok.com/ZMabc123/';
    lastTripId = 't1';
    addTearDown(() {
      shareInbox.value = null;
      lastTripId = null;
    });
    await tester.pumpWidget(_app(ShareScreen(now: DateTime(2027, 3, 1))));
    await tester.pumpAndSettle();

    expect(find.text('טיקטוק'), findsOneWidget);
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'בודפשט עם מיכל · 13.3')).selected, isTrue);
    await expectLater(find.byType(ShareScreen), matchesGoldenFile('goldens/share.png'));
  });
}
