import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthClientOptions, SupabaseClient;
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/place_sources.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/web_api.dart';
import 'package:trips/src/imports/ai_permission.dart';
import 'package:trips/src/place/mini_map.dart';
import 'package:trips/src/place/place_about.dart';
import 'package:trips/src/place/place_sheet.dart';
import 'package:trips/src/pool/pool_screen.dart';
import 'package:trips/src/settings/language.dart' show l10nProvider;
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

const _texts = {
  'p1': 'טיילת מרפסות ומגדלים בסגנון ניאו־רומנסקי על גבעת הטירה, עם אחד הנופים היפים אל הדנובה ובניין הפרלמנט.',
  'p2': 'מהמרחצאות הגדולים באירופה, בארמון צהוב ניאו־בארוקי בפארק העיר, עם בריכות חוץ חמות גם בחורף.',
  'p3': 'בר ההריסות הראשון והמפורסם בעיר, בבניין נטוש ברובע היהודי שמלא ברהיטים ובחפצים ישנים.',
};

/// The server: it writes about two places in each call, and doesn't know p4.
class _Server {
  _Server({this.allowed = false, this.fails = false});

  bool allowed;
  bool fails;
  int calls = 0;
  final written = <String, String?>{};

  WebApi get api => WebApi(
    () async => 'token-1',
    baseUrl: 'https://trips.test',
    client: MockClient((r) async {
      calls++;
      expect(r.url.path, '/api/trips/t1/places/about');
      expect(jsonDecode(r.body), {'locale': 'he'});
      if (fails) return http.Response('{}', 502);
      final next = places.map((p) => p.id).where((id) => !written.containsKey(id)).take(2).toList();
      for (final id in next) {
        written[id] = _texts[id];
      }
      return http.Response(jsonEncode({'handled': next.length, 'left': places.length - written.length}), 200);
    }),
  );
}

class _Permission extends AiPermission {
  _Permission(this.server) : super.places();

  final _Server server;

  @override
  Future<bool> build() async => server.allowed;

  @override
  Future<void> set(bool allowed) async {
    server.allowed = allowed;
    if (ref.mounted) state = AsyncData(allowed);
  }
}

Future<void> _show(WidgetTester tester, _Server server, Widget home) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        supabaseProvider.overrideWithValue(
          SupabaseClient('http://localhost', 'test', authOptions: const AuthClientOptions(autoRefreshToken: false)),
        ),
        l10nProvider.overrideWithValue(he),
        tripDataProvider.overrideWith((ref, id) async => tripData),
        tripSourcesProvider.overrideWith((ref, id) async => const <String, List<PlaceSource>>{}),
        sourceImportProvider.overrideWith((ref, id) async => null),
        miniMapProvider.overrideWithValue((lat, lng) => const ColoredBox(color: Color(0xFFEEF0E6))),
        webApiProvider.overrideWithValue(server.api),
        aiPlacesPermissionProvider.overrideWith(() => _Permission(server)),
        placeAboutProvider.overrideWith((ref, id) async => {...server.written}),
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

Widget _sheet(String id) => Scaffold(backgroundColor: Sunset.ground, body: PlaceSheet(tripId: 't1', placeId: id));

void main() {
  setUpAll(_loadFonts);

  testWidgets('opening the pool describes every place, batch by batch', (tester) async {
    final server = _Server(allowed: true);
    await _show(tester, server, const PoolScreen(tripId: 't1'));
    expect(server.calls, 2);
    expect(server.written.keys, ['p1', 'p2', 'p3', 'p4']);
    expect(find.text(_texts['p2']!), findsOneWidget);
    await expectLater(find.byType(PoolScreen), matchesGoldenFile('goldens/pool_about.png'));
  });

  testWidgets('nothing is sent without permission, and the place offers to ask', (tester) async {
    final server = _Server();
    await _show(tester, server, _sheet('p2'));
    expect(server.calls, 0);

    await tester.tap(find.text('לכתוב תיאורים למקומות'));
    await tester.pumpAndSettle();
    expect(find.textContaining('OpenRouter'), findsOneWidget);
    await expectLater(find.byType(AiPermissionSheet), matchesGoldenFile('goldens/ai_places_permission.png'));
    await tester.tap(find.text('לא עכשיו'));
    await tester.pumpAndSettle();
    expect((server.allowed, server.calls), (false, 0));

    await tester.tap(find.text('לכתוב תיאורים למקומות'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('לאשר ולכתוב תיאורים'));
    await tester.pumpAndSettle();
    expect((server.allowed, server.calls), (true, 2));
    expect(find.text(_texts['p2']!), findsOneWidget);
    expect(find.text(he.placeAboutByAi), findsOneWidget);
    await expectLater(find.byType(PlaceSheet), matchesGoldenFile('goldens/place_about.png'));
  });

  testWidgets('a place the AI does not know shows nothing', (tester) async {
    final server = _Server(allowed: true)..written.addAll({..._texts, 'p4': null});
    await _show(tester, server, _sheet('p4'));
    expect(server.calls, 0);
    expect(find.text(he.placeAbout), findsNothing);
    expect(find.text(he.placeAboutOffer), findsNothing);
  });

  testWidgets('a failed call is not repeated and leaves the pool as it was', (tester) async {
    final server = _Server(allowed: true, fails: true);
    await _show(tester, server, const PoolScreen(tripId: 't1'));
    expect(server.calls, 1);
    expect(find.text('Kazinczy u. 14'), findsOneWidget);
  });
}
