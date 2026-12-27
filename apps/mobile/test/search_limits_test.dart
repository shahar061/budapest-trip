import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/data/errors.dart';
import 'package:trips/src/data/models.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/web_api.dart';
import 'package:trips/src/place/locate_sheet.dart';
import 'package:trips/src/theme.dart';

import 'helpers.dart';

http.Response _json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

WebApi _api(Future<http.Response> Function(http.Request r) answer) =>
    WebApi(() async => 'token-1', client: MockClient(answer), baseUrl: 'https://trips.test');

void main() {
  test('a used-up search limit is worded in the app\'s language', () async {
    for (final (code, text) in [
      (searchLimitPersonCode, en.searchLimitPerson),
      (searchLimitAppCode, en.searchLimitApp),
    ]) {
      final api = _api((r) async => _json({'error': 'בעברית', 'code': code}, 429));
      try {
        await api.searchPlaces('t1', 'szimpla');
        fail('should have thrown');
      } on WebApiException catch (e) {
        expect(e.isSearchLimit, isTrue);
        expect(errorText(e, en), text);
      }
    }
  });

  testWidgets('finding many locations stops at the limit and keeps what was found', (tester) async {
    var calls = 0;
    final api = _api((r) async {
      calls++;
      if (calls > 1) return _json({'error': 'x', 'code': searchLimitPersonCode}, 429);
      return _json({
        'results': [
          {'name': 'Szimpla Kert', 'address': 'Kazinczy u. 14', 'lat': 47.497, 'lng': 19.063, 'ref': 'here:1'},
        ],
      });
    });
    final places = [
      for (final n in ['Szimpla', 'Gerbeaud', 'Rudas']) Place(id: n, name: n, category: PlaceCategory.other),
    ];
    await tester.pumpWidget(ProviderScope(
      overrides: [webApiProvider.overrideWithValue(api)],
      child: MaterialApp(
        theme: buildTheme(),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(onPressed: () => locateMissing(context, tripId: 't1', places: places), child: const Text('open')),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.text(en.searchLimitPerson), findsOneWidget);
    expect(find.text(en.locateFound(1, 3)), findsOneWidget);
    expect(find.text(en.locateSaveCount(1)), findsOneWidget);
  });
}
