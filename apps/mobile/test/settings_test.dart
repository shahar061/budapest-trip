import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/notifications/countdown_service.dart' show prefsProvider;
import 'package:trips/src/settings/language.dart';
import 'package:trips/src/settings/settings_screen.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/trips/trips_screen.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('Rubik');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
  }
  await loader.load();
  await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

// Signed out: saving to the account fails, so the choice stays on the phone as unsent.
final _db = SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false));

final _trips = [
  Trip(id: 't1', name: 'Budapest & Vienna', startDate: DateTime(2027, 3, 12), endDate: DateTime(2027, 3, 19), destination: 'Budapest', countryCodes: const ['HU', 'AT']),
  Trip(id: 't0', name: 'Rome', startDate: DateTime(2026, 5, 4), endDate: DateTime(2026, 5, 9), destination: 'Rome'),
];

/// The app as main.dart builds it: the language comes from the setting.
class _App extends ConsumerWidget {
  const _App(this.router);

  final GoRouter router;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    locale: ref.watch(languageProvider).locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localeListResolutionCallback: (phone, _) => resolveAppLocale(phone),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    routerConfig: router,
  );
}

void main() {
  setUpAll(_loadFonts);

  test('the phone language decides when the setting is "like my device"', () {
    expect(resolveAppLocale(const [Locale('fr'), Locale('en', 'US')]), const Locale('en'));
    expect(resolveAppLocale(const [Locale('iw')]), const Locale('he'));
    expect(resolveAppLocale(const [Locale('fr'), Locale('de', 'AT')]), const Locale('de'));
    expect(resolveAppLocale(const [Locale('es', 'MX')]), const Locale('es'));
    expect(resolveAppLocale(const [Locale('pt', 'BR')]), const Locale('pt'));
    expect(resolveAppLocale(const [Locale('it')]), const Locale('it'));
    expect(resolveAppLocale(const [Locale('fr')]), const Locale('he'));
    expect(resolveAppLocale(null), const Locale('he'));
    expect(LanguagePref.fromColumn('en'), LanguagePref.en);
    expect(LanguagePref.fromColumn('pt'), LanguagePref.pt);
    expect(LanguagePref.fromColumn(null), LanguagePref.auto);
    expect(LanguagePref.fromColumn('auto'), LanguagePref.auto);
    expect(LanguagePref.fromColumn('fr'), LanguagePref.auto);
    expect(LanguagePref.auto.column, isNull);
  });

  testWidgets('switching to English turns the app around at once', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'language': 'he'});
    final prefs = await SharedPreferences.getInstance();
    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(path: '/', builder: (context, state) => TripsScreen(now: DateTime(2027, 3, 1))),
        GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          supabaseProvider.overrideWithValue(_db),
          tripsProvider.overrideWith((ref) async => _trips),
        ],
        child: _App(router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('הגדרות'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(SettingsScreen))), TextDirection.rtl);

    await tester.tap(find.byKey(const ValueKey('language-en')));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(SettingsScreen))), TextDirection.ltr);
    expect(prefs.getString('language'), 'en');
    expect(prefs.getBool('language.unsent'), isTrue);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/settings_en.png'));

    router.go('/');
    await tester.pumpAndSettle();
    expect(find.text('Tripalm'), findsOneWidget);
    expect(find.text('11 days to go'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/trips_en.png'));
  });
}
