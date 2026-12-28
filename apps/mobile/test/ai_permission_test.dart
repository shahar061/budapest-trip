import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthClientOptions, SupabaseClient;
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/add/import_sheet.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/web_api.dart';
import 'package:trips/src/imports/ai_permission.dart';
import 'package:trips/src/imports/import_allowance.dart';
import 'package:trips/src/share/share_intake.dart';
import 'package:trips/src/share/share_screen.dart';
import 'package:trips/src/theme.dart';

import 'helpers.dart';

/// The account's setting, and a server that refuses imports without it.
class _Account {
  _Account({this.allowed = false, this.saves = true});

  bool allowed;
  bool saves;
  int posts = 0;

  WebApi get api => WebApi(
    () async => 'token-1',
    baseUrl: 'https://trips.test',
    client: MockClient((r) async {
      http.Response json(Object body, int status) =>
          http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});
      if (r.method == 'GET') return json({'allowance': null}, 200);
      posts++;
      return allowed ? json({'id': 'v1'}, 202) : json({'error': 'בעברית', 'code': 'ai_permission'}, 403);
    }),
  );
}

class _Permission extends AiPermission {
  _Permission(this.account);

  final _Account account;

  @override
  Future<bool> build() async => account.allowed;

  @override
  Future<void> set(bool allowed) async {
    if (!account.saves) throw WebApiException((l10n) => l10n.aiPermissionFailed);
    account.allowed = allowed;
    if (ref.mounted) state = AsyncData(allowed);
  }
}

/// A signed-in client of a database that keeps the answer on [account].
Future<SupabaseClient> _database(_Account account) async {
  String part(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  final expires = DateTime.now().add(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000;
  final db = SupabaseClient(
    'http://localhost',
    'test',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
    httpClient: MockClient((r) async {
      if (r.method == 'POST') account.allowed = (jsonDecode(r.body) as Map)['ai_import_allowed_at'] != null;
      final row = {'ai_import_allowed_at': account.allowed ? '2026-12-28T08:00:00Z' : null};
      return http.Response(jsonEncode([row]), 200, headers: {'content-type': 'application/json'}, request: r);
    }),
  );
  await db.auth.recoverSession(jsonEncode({
    'access_token': '${part({'alg': 'HS256'})}.${part({'sub': 'u1', 'exp': expires})}.${part('x')}',
    'token_type': 'bearer',
    'expires_in': 86400,
    'expires_at': expires,
    'refresh_token': 'r',
    'user': {'id': 'u1', 'aud': 'authenticated', 'created_at': '2026-12-01T00:00:00Z', 'app_metadata': <String, dynamic>{}, 'user_metadata': <String, dynamic>{}},
  }));
  return db;
}

/// With [db], the app's own way of saving the answer; a stand-in without it.
Future<void> _show(WidgetTester tester, _Account account, Widget home, {SupabaseClient? db}) async {
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        webApiProvider.overrideWithValue(account.api),
        if (db != null) supabaseProvider.overrideWithValue(db) else aiPermissionProvider.overrideWith(() => _Permission(account)),
        importAllowanceProvider.overrideWith((ref, id) async => null),
        importsProvider.overrideWith((ref, id) async => const []),
        tripsProvider.overrideWith((ref) async => [trip]),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The import sheet open over a screen, with a link pasted. [result] gets what it closes with.
Future<void> _paste(WidgetTester tester, _Account account, {void Function(String?)? result, SupabaseClient? db}) async {
  await _show(
    tester,
    account,
    Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            final id = await showModalBottomSheet<String>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Sunset.ground,
              builder: (_) => const ImportSheet(tripId: 't1'),
            );
            result?.call(id);
          },
          child: const Text('open'),
        ),
      ),
    ),
    db: db,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'https://vt.tiktok.com/x');
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Rubik');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Rubik-$w.ttf'));
  }
  await loader.load();
  await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('the first import asks, and a yes is saved and starts it', (tester) async {
    final account = _Account();
    String? closedWith;
    await _paste(tester, account, result: (id) => closedWith = id);
    await _tap(tester, he.importFind);
    expect(find.text(he.aiAskTitle), findsOneWidget);
    expect(find.text(he.aiAskWhoBody), findsOneWidget);
    expect(account.allowed, isFalse);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/ai_permission.png'));

    await _tap(tester, he.aiAskAllowAndFind);
    expect(account.allowed, isTrue);
    expect(account.posts, 2);
    expect(closedWith, 'v1');
  });

  // Nothing on the import sheet watches the permission, so it used to be gone by the time of the yes.
  testWidgets('a yes given after a while is saved to the account', (tester) async {
    final account = _Account();
    String? closedWith;
    final db = (await tester.runAsync(() => _database(account)))!;
    await _paste(tester, account, result: (id) => closedWith = id, db: db);
    await _tap(tester, he.importFind);
    await tester.pump(const Duration(seconds: 30));
    await _tap(tester, he.aiAskAllowAndFind);
    expect(find.textContaining('Ref'), findsNothing);
    expect(account.allowed, isTrue);
    expect(account.posts, 2);
    expect(closedWith, 'v1');
  });

  testWidgets('no question once they agreed', (tester) async {
    final account = _Account(allowed: true);
    String? closedWith;
    await _paste(tester, account, result: (id) => closedWith = id);
    await _tap(tester, he.importFind);
    expect(find.text(he.aiAskTitle), findsNothing);
    expect(closedWith, 'v1');
  });

  testWidgets('"not now" sends nothing, keeps the link and offers adding by hand', (tester) async {
    final account = _Account();
    await _paste(tester, account);
    await _tap(tester, he.importFind);
    await _tap(tester, he.aiAskNotNow);
    expect(account.allowed, isFalse);
    expect(account.posts, 1);
    expect(find.byType(AiDeclinedNote), findsOneWidget);
    expect(find.text('https://vt.tiktok.com/x'), findsOneWidget);
    expect(find.text(he.importByHand), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/ai_permission_declined.png'));

    // They can change their mind.
    await _tap(tester, he.importFind);
    expect(find.text(he.aiAskTitle), findsOneWidget);
  });

  testWidgets('swiping the question away is not a yes', (tester) async {
    final account = _Account();
    await _paste(tester, account);
    await _tap(tester, he.importFind);
    await tester.tapAt(const Offset(195, 10));
    await tester.pumpAndSettle();
    expect(find.text(he.aiAskTitle), findsNothing);
    expect(account.allowed, isFalse);
    expect(account.posts, 1);
  });

  testWidgets('an answer that was not saved starts nothing and says so', (tester) async {
    final account = _Account(saves: false);
    await _paste(tester, account);
    await _tap(tester, he.importFind);
    await _tap(tester, he.aiAskAllowAndFind);
    expect(account.posts, 1);
    expect(find.text(he.aiPermissionFailed), findsOneWidget);
  });

  testWidgets('a link shared from another app asks too', (tester) async {
    shareInbox.value = 'https://vt.tiktok.com/x';
    addTearDown(() => shareInbox.value = null);
    final account = _Account();
    await _show(tester, account, const ShareScreen());
    await _tap(tester, he.importFind);
    expect(find.text(he.aiAskTitle), findsOneWidget);
    await _tap(tester, he.aiAskNotNow);
    expect(find.byType(AiDeclinedNote), findsOneWidget);
    expect(account.posts, 1);
  });

  testWidgets('settings: off at once, on only after the question', (tester) async {
    final account = _Account(allowed: true);
    await _show(tester, account, const Scaffold(body: AiImportSwitch()));
    bool on() => tester.widget<Switch>(find.byType(Switch)).value;
    expect(on(), isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(account.allowed, isFalse);
    expect(on(), isFalse);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text(he.aiAskTitle), findsOneWidget);
    expect(account.allowed, isFalse);
    await _tap(tester, he.aiAskAllow);
    expect(account.allowed, isTrue);
    expect(on(), isTrue);
  });
}
