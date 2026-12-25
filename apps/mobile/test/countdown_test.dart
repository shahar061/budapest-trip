import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/notifications/countdown.dart';
import 'package:trips/src/notifications/countdown_service.dart';
import 'package:trips/src/notifications/notifications_screen.dart';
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

/// The phone's notifications, without a phone.
class _FakeNotifications extends CountdownNotifications {
  _FakeNotifications({this.on = true});

  final bool on;

  @override
  Future<bool> allowed() async => on;
}

final _stay = Stay(
  id: 's1',
  name: 'Hotel Moments',
  checkIn: DateTime(2027, 3, 13),
  checkOut: DateTime(2027, 3, 17),
  createdAt: DateTime(2027, 1, 1),
  checkInTime: '15:00',
);

void main() {
  // trip (helpers.dart): בודפשט, 13.3.2027 to 17.3.2027.
  final now = DateTime(2027, 3, 1, 12);

  group('schedule', () {
    test('four reminders: a week, 3 days, the evening before and the morning of', () {
      final r = plan(he, trip, const CountdownFacts(), now: now);
      expect(r.map((x) => x.kind), Countdown.values);
      expect(r.map((x) => x.at), [
        DateTime(2027, 3, 6, 9),
        DateTime(2027, 3, 10, 9),
        DateTime(2027, 3, 12, 19),
        DateTime(2027, 3, 13, 7),
      ]);
    });

    test('reminders already past and kinds turned off are left out', () {
      final r = plan(he, trip, const CountdownFacts(), now: DateTime(2027, 3, 11), off: {Countdown.tripDay});
      expect(r.map((x) => x.kind), [Countdown.dayBefore]);
    });

    test('ids are stable per trip and kind, and differ between them', () {
      final ids = {for (final k in Countdown.values) reminderId('t1', k)};
      expect(ids, hasLength(4));
      expect(reminderId('t1', Countdown.week), reminderId('t1', Countdown.week));
      expect(reminderId('t2', Countdown.week), isNot(reminderId('t1', Countdown.week)));
      expect(ids.every((id) => id >= 0 && id <= 0x7FFFFFFF), isTrue);
    });
  });

  group('words', () {
    test('with everything known', () {
      final f = CountdownFacts(
        openTasks: 6,
        packed: 4,
        toPack: 12,
        stays: [_stay],
        documents: 3,
        dayOne: const [('10:40', 'טיסה לבודפשט'), ('20:00', 'סימפלה קרט')],
        weather: const Weather(maxC: 4, minC: -1, code: 61),
      );
      final r = plan(he, trip, f, now: now);
      expect(r[0].title, 'עוד שבוע בבודפשט');
      expect(r[0].body, 'נשארו 6 משימות ברשימה לפני הטיול.');
      expect(r[0].target, CountdownTarget.checklist);
      expect(r[1].body, 'ארזת 4 מתוך 12 פריטים.');
      expect(r[1].target, CountdownTarget.packing);
      expect(r[2].title, 'מחר טסים!');
      expect(r[2].body, 'בבודפשט מחר -1°–4°, גשם קל. 3 מסמכים שמורים במסמכים, גם בלי קליטה.');
      expect(r[3].body, 'טיסה לבודפשט ב־10:40. צ׳ק־אין בHotel Moments מ־15:00. ואחר כך: סימפלה קרט ב־20:00.');
      expect(r[3].payload, 't1|today');
    });

    test('with nothing known yet', () {
      final r = plan(he, trip, const CountdownFacts(), now: now);
      expect(r[0].body, 'עוד אין לינה בטיול. זה הזמן לסגור מלון.');
      expect(r[0].target, CountdownTarget.stays);
      expect(r[1].body, 'זה הזמן להוציא את המזוודה.');
      expect(r[2].body, 'כדאי לוודא שהדרכונים וכרטיסי הטיסה זמינים.');
      expect(r[3].body, 'נסיעה טובה! הלו״ז של היום מחכה באפליקציה.');
    });

    test('one open task, everything packed', () {
      final r = plan(he, trip, const CountdownFacts(openTasks: 1, packed: 9, toPack: 9), now: now);
      expect(r[0].body, 'נשארה משימה אחת ברשימה לפני הטיול.');
      expect(r[1].body, 'כל הרשימה שלך כבר ארוזה.');
    });
  });

  group('taps', () {
    test('a tap names the trip and the screen', () {
      expect(parseTap('t1|documents'), (tripId: 't1', target: CountdownTarget.documents, action: null));
      expect(parseTap('t1|documents', action: 'mute')?.action, 'mute');
      expect(parseTap('t1|unknown')?.target, CountdownTarget.today);
      expect(parseTap(null), isNull);
      expect(parseTap('nonsense'), isNull);
    });
  });

  group('settings', () {
    setUpAll(_loadFonts);

    Future<Widget> app({bool on = true}) async {
      SharedPreferences.setMockInitialValues({'countdown.off': ['threeDays']});
      final prefs = await SharedPreferences.getInstance();
      return ProviderScope(
        overrides: [
          supabaseProvider.overrideWithValue(SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false))),
          tripDataProvider.overrideWith((ref, id) async => tripData),
          prefsProvider.overrideWithValue(prefs),
          countdownNotificationsProvider.overrideWithValue(_FakeNotifications(on: on)),
        ],
        child: MaterialApp(
          theme: buildTheme(),
          locale: const Locale('he'),
          supportedLocales: const [Locale('he')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: NotificationsScreen(tripId: 't1', now: now),
        ),
      );
    }

    Future<void> phone(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
    }

    testWidgets('עוד › התראות: the trip, its four reminders and the test button', (tester) async {
      await phone(tester);
      await tester.pumpWidget(await app());
      await tester.pumpAndSettle();
      expect(find.text('12'), findsOneWidget);
      expect(find.text('ספירה לאחור לטיול הזה'), findsOneWidget);
      for (final k in Countdown.values) {
        expect(find.text(k.label(he)), findsOneWidget);
      }
      expect(find.textContaining('09:00 · משימות פתוחות'), findsOneWidget);
      expect(find.text('שלחו לי התראת ניסיון'), findsOneWidget);
      expect(find.text('ההתראות של האפליקציה כבויות בטלפון.'), findsNothing);
      // The 3-day reminder was turned off before.
      final switches = tester.widgetList<SwitchListTile>(find.byType(SwitchListTile)).toList();
      expect(switches.map((s) => s.value), [true, true, false, true, true]);
      await expectLater(find.byType(NotificationsScreen), matchesGoldenFile('goldens/notifications.png'));

      // Muting the trip turns every reminder off and locks them.
      await tester.tap(find.text('ספירה לאחור לטיול הזה'));
      await tester.pumpAndSettle();
      final muted = tester.widgetList<SwitchListTile>(find.byType(SwitchListTile)).toList();
      expect(muted.map((s) => s.value), [false, false, false, false, false]);
      expect(muted.skip(1).every((s) => s.onChanged == null), isTrue);
    });

    testWidgets('says so when the phone blocks the app', (tester) async {
      await phone(tester);
      await tester.pumpWidget(await app(on: false));
      await tester.pumpAndSettle();
      expect(find.text('ההתראות של האפליקציה כבויות בטלפון.'), findsOneWidget);
      expect(find.text('להפעיל'), findsOneWidget);
    });
  });
}
