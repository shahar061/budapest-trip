import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/auth/auth_service.dart';
import 'package:trips/src/auth/sign_in_screen.dart';
import 'package:trips/src/data/cover.dart';
import 'package:trips/src/data/live_sync.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/home/home_screen.dart';
import 'package:trips/src/pool/pool_screen.dart';
import 'package:trips/src/router.dart';
import 'package:trips/src/theme.dart';
import 'package:trips/src/today/today_screen.dart';

import 'helpers.dart';

Future<void> _loadRubik() async {
  final loader = FontLoader('Rubik');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
  }
  await loader.load();
  // Real icons in the golden screenshots instead of placeholder boxes.
  await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

Widget _app(Widget child, {CoverPhoto? cover}) => ProviderScope(
      overrides: [
        supabaseProvider.overrideWithValue(SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false))),
        tripDataProvider.overrideWith((ref, id) async => tripData),
        coverPhotoProvider.overrideWith((ref, id) async => cover),
      ],
      child: MaterialApp(
        theme: buildTheme(),
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      ),
    );

class _FakeAuth extends Fake implements AuthService {
  String? signedIn;

  @override
  Future<void> signInWithPassword(String email, String password) async {
    if (password != 'right') throw const AuthException('Invalid login credentials');
    signedIn = email;
  }
}

void main() {
  setUpAll(_loadRubik);

  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('today shows the next stop and marks earlier ones done', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(TodayScreen(tripId: 't1', now: DateTime(2027, 3, 14, 13, 5))));
    await tester.pumpAndSettle();

    expect(find.text('יום 2 בבודפשט'), findsOneWidget);
    expect(find.text('הבא בתור'), findsOneWidget);
    expect(find.text('בעוד 25 דק׳'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget); // מצודת הדייגים, 09:30–11:00
    expect(find.text('תחב״צ'), findsOneWidget);
    await expectLater(find.byType(TodayScreen), matchesGoldenFile('goldens/today.png'));
  });

  testWidgets('the header photo credits its photographer and can be swapped', (tester) async {
    await phone(tester);
    const cover = CoverPhoto(
      id: 'p1',
      url: 'https://images.unsplash.com/photo-1?w=1200',
      author: 'Jane Doe',
      authorUrl: 'https://unsplash.com/@jane?utm_source=trips_app&utm_medium=referral',
      link: 'https://unsplash.com/photos/p1?utm_source=trips_app&utm_medium=referral',
      color: '#402060',
    );
    await tester.pumpWidget(_app(TodayScreen(tripId: 't1', now: DateTime(2027, 3, 1)), cover: cover));
    await tester.pumpAndSettle();

    expect(find.text('Jane Doe'), findsOneWidget);
    expect(find.text('Unsplash'), findsOneWidget);
    expect(find.byTooltip('תמונה אחרת'), findsOneWidget);
    expect(find.byTooltip('החשבון שלי'), findsOneWidget);
    expect(find.text('עוד 12 ימים'), findsOneWidget); // the trip starts 13.3.27
  });

  testWidgets('picking another day shows its plan and no next-up card', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(TodayScreen(tripId: 't1', now: DateTime(2027, 3, 14, 13, 5))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();

    expect(find.text('יום 3 בבודפשט'), findsOneWidget);
    expect(find.text('סיור בפרלמנט'), findsOneWidget);
    expect(find.text('הבא בתור'), findsNothing);
  });

  testWidgets('the pool filters by category', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(const PoolScreen(tripId: 't1')));
    await tester.pumpAndSettle();
    expect(find.text('הכל 4'), findsOneWidget);
    await expectLater(find.byType(PoolScreen), matchesGoldenFile('goldens/pool.png'));

    await tester.tap(find.widgetWithText(ChoiceChip, 'שווקים'));
    await tester.pumpAndSettle();
    expect(find.text('השוק הגדול'), findsOneWidget);
    expect(find.text('סימפלה קרט'), findsNothing);
  });

  testWidgets('sign-in offers Apple on iOS and Google everywhere', (tester) async {
    await phone(tester);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await tester.pumpWidget(_app(const SignInScreen(missingConfig: [])));
    await tester.pumpAndSettle();
    expect(find.text('המשך עם Apple'), findsOneWidget);
    expect(find.text('המשך עם Google'), findsOneWidget);
    await expectLater(find.byType(SignInScreen), matchesGoldenFile('goldens/sign_in.png'));

    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await tester.pumpWidget(_app(const SignInScreen(missingConfig: [])));
    await tester.pumpAndSettle();
    expect(find.text('המשך עם Apple'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('store reviewers sign in with an email and password', (tester) async {
    await phone(tester);
    final auth = _FakeAuth();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(auth)],
        child: MaterialApp(
          theme: buildTheme(),
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SignInScreen(missingConfig: []),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('App store reviewer sign-in'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Email'), 'reviewer@example.com');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'wrong');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Sign-in failed: Invalid login credentials'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sign_in_reviewer_en.png'));

    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'right');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(auth.signedIn, 'reviewer@example.com');
    expect(find.widgetWithText(TextField, 'Email'), findsNothing);
  });

  testWidgets('sign-in names missing build settings instead of failing later', (tester) async {
    await phone(tester);
    await tester.pumpWidget(_app(const SignInScreen(missingConfig: ['SUPABASE_URL'])));
    await tester.pumpAndSettle();
    expect(find.textContaining('SUPABASE_URL'), findsOneWidget);
    expect(find.text('המשך עם Google'), findsNothing);
  });

  testWidgets('a trip opens on הטיול and its tabs switch screens', (tester) async {
    await phone(tester);
    final router = buildRouter(signedIn: () => true, initialLocation: '/t/t1');
    await tester.pumpWidget(ProviderScope(
      overrides: [
        supabaseProvider.overrideWithValue(SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false))),
        tripDataProvider.overrideWith((ref, id) async => tripData),
        // No Realtime server in tests.
        tripLiveProvider.overrideWith((ref, id) {}),
      ],
      child: MaterialApp.router(
        theme: buildTheme(),
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    ));
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/t/t1/home');
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.text('לו״ז'));
    await tester.pumpAndSettle();
    expect(find.byType(TodayScreen), findsOneWidget);

    await tester.tap(find.text('מאגר'));
    await tester.pumpAndSettle();
    expect(find.byType(PoolScreen), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/t/t1/pool');

    await tester.tap(find.text('עוד'));
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/t/t1/more');
  });

  testWidgets('signed out, any route lands on sign-in', (tester) async {
    await phone(tester);
    final router = buildRouter(signedIn: () => false, initialLocation: '/t/t1/pool');
    await tester.pumpWidget(_appRouter(router));
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/sign-in');
  });
}

Widget _appRouter(GoRouter router) => ProviderScope(
      overrides: [
        supabaseProvider.overrideWithValue(SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false))),
      ],
      child: MaterialApp.router(
        theme: buildTheme(),
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    );
