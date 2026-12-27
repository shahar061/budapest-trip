import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/account/account_deletion.dart';
import 'package:trips/src/account/delete_account_screen.dart';
import 'package:trips/src/auth/auth_service.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/web_api.dart';
import 'package:trips/src/notifications/countdown_service.dart' show prefsProvider;
import 'package:trips/src/settings/settings_screen.dart';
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

final _db = SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false));

class _FakeDeletion implements AccountDeletion {
  final calls = <Map<String, String?>>[];
  Object? error;
  bool appleRevoked = true;

  @override
  Future<bool> delete(Map<String, String?> trips) async {
    calls.add(trips);
    if (error case final e?) throw e;
    return appleRevoked;
  }
}

/// As `account_deletion_preview` returns it.
final _preview = DeletionPreview.fromJson({
  'shared': [
    {
      'id': 't1',
      'name': 'בודפשט',
      'members': [
        {'user_id': 'noa', 'name': 'נועה'},
        {'user_id': 'michal', 'name': 'מיכל'},
        {'user_id': 'yoav', 'name': 'יואב'},
      ],
    },
    {
      'id': 't2',
      'name': 'ליסבון',
      'members': [
        {'user_id': 'michal', 'name': 'מיכל'},
      ],
    },
  ],
  'own_trips': 2,
  'documents': 6,
});

void main() {
  setUpAll(_loadFonts);

  late _FakeDeletion deletion;
  late int previews;
  setUp(() {
    deletion = _FakeDeletion();
    previews = 0;
  });

  Future<void> open(WidgetTester tester, {DeletionPreview? preview, String at = '/settings/delete-account', String lang = 'he'}) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'language': lang});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseProvider.overrideWithValue(_db),
          prefsProvider.overrideWithValue(prefs),
          accountDeletionProvider.overrideWithValue(deletion),
          deletionPreviewProvider.overrideWith((ref) async {
            previews++;
            return preview ?? _preview;
          }),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: GoRouter(
            initialLocation: at,
            routes: [
              GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
              GoRoute(path: '/settings/delete-account', builder: (context, state) => const DeleteAccountScreen()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester, [AppLocalizations? l10n]) async {
    await tester.tap(find.text((l10n ?? he).deleteAccountContinue));
    await tester.pumpAndSettle();
    await tester.tap(find.text((l10n ?? he).deleteAccountForever));
    await tester.pumpAndSettle();
  }

  testWidgets('settings lead to the privacy policy and to deleting the account', (tester) async {
    await open(tester, at: '/settings');
    expect(find.text(he.privacyPolicy), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/settings_privacy.png'));
    // Below the fold: the list of settings is longer than the screen.
    await tester.scrollUntilVisible(find.text(he.deleteAccount), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text(he.deleteAccount));
    await tester.pumpAndSettle();
    expect(find.byType(DeleteAccountScreen), findsOneWidget);
  });

  testWidgets('shared trips go to whoever joined first unless chosen otherwise', (tester) async {
    await open(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/delete_account.png'));
    expect(find.text('החשבון, 2 טיולים שרק שלך, 6 מסמכים שהעלית'), findsOneWidget);
    // Only a trip with several others offers a choice of organizer.
    expect(find.text(he.deleteAccountChange), findsOneWidget);
    await confirm(tester);
    expect(deletion.calls, [
      {'t1': 'noa', 't2': 'michal'},
    ]);
    expect(find.text(he.deleteAccountDone), findsOneWidget);
  });

  testWidgets('another organizer can be picked, and a trip can be deleted for everyone', (tester) async {
    await open(tester);
    await tester.tap(find.text(he.deleteAccountChange));
    await tester.pumpAndSettle();
    await tester.tap(find.text('יואב'));
    await tester.pumpAndSettle();
    expect(find.text(he.deleteAccountHeir('יואב')), findsOneWidget);
    await tester.tap(find.text(he.deleteAccountDropTrip).last);
    await tester.pumpAndSettle();
    expect(find.text(he.deleteAccountDropHint), findsOneWidget);
    await tester.tap(find.text(he.deleteAccountContinue));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/delete_account_confirm.png'));
    await tester.tap(find.text(he.deleteAccountForever));
    await tester.pumpAndSettle();
    expect(deletion.calls, [
      {'t1': 'yoav', 't2': null},
    ]);
  });

  testWidgets('cancel deletes nothing', (tester) async {
    await open(tester);
    await tester.tap(find.text(he.deleteAccountContinue));
    await tester.pumpAndSettle();
    await tester.tap(find.text(he.cancel));
    await tester.pumpAndSettle();
    expect(deletion.calls, isEmpty);
  });

  testWidgets("closing Apple's sheet says nothing and keeps the screen", (tester) async {
    deletion.error = SignInCancelled();
    await open(tester);
    await confirm(tester);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text(he.deleteAccountContinue), findsOneWidget);
  });

  testWidgets('when the travelers changed meanwhile, the choices are shown again', (tester) async {
    deletion.error = WebApiException.server(409, null, code: 'choices_outdated');
    await open(tester);
    await confirm(tester);
    expect(find.text(he.deleteAccountOutdated), findsOneWidget);
    expect(previews, 2);
  });

  testWidgets('without shared trips only the summary shows, in English too', (tester) async {
    deletion.appleRevoked = false;
    await open(tester, lang: 'en', preview: const DeletionPreview(shared: [], ownTrips: 1, documents: 0));
    expect(find.text(en.deleteAccountShared), findsNothing);
    expect(find.text('Your account, 1 trip that is only yours'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/delete_account_en.png'));
    await confirm(tester, en);
    expect(deletion.calls, [<String, String?>{}]);
    expect(find.text(en.deleteAccountDoneApple), findsOneWidget);
  });

  test('the request carries the choices, the Apple code and the token', () async {
    late http.Request sent;
    final api = WebApi(
      () async => 'token',
      baseUrl: 'https://example.test',
      client: MockClient((r) async {
        sent = r;
        return http.Response('{"appleRevoked":false}', 200);
      }),
    );
    expect(await api.deleteAccount({'t1': 'noa', 't2': null}, appleCode: 'c'), isFalse);
    expect('${sent.method} ${sent.url}', 'POST https://example.test/api/account/delete');
    expect(sent.headers['Authorization'], 'Bearer token');
    expect(jsonDecode(sent.body), {
      'trips': {'t1': 'noa', 't2': null},
      'appleCode': 'c',
    });
  });

  test('a deleted account has no name left', () {
    final m = Member.fromJson({'user_id': 'x', 'removed_at': '2026-12-26T00:00:00Z', 'account_deleted': true});
    expect(m.active, isFalse);
    expect(m.label(he), he.travelerDeleted);
  });
}
