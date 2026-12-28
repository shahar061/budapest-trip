import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trips/l10n/app_localizations.dart';
import 'package:trips/src/add/import_sheet.dart';
import 'package:trips/src/data/errors.dart';
import 'package:trips/src/data/providers.dart';
import 'package:trips/src/data/web_api.dart';
import 'package:trips/src/imports/import_allowance.dart';
import 'package:trips/src/imports/imports_screen.dart';
import 'package:trips/src/theme.dart';

import 'helpers.dart';

ImportAllowance _used({int trip = 0, int person = 0}) =>
    ImportAllowance(tripUsed: trip, tripLimit: 5, personUsed: person, personLimit: 10);

http.Response _json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

WebApi _api(Future<http.Response> Function(http.Request r) answer) =>
    WebApi(() async => 'token-1', client: MockClient(answer), baseUrl: 'https://trips.test');

Widget _app(Widget child, {ImportAllowance? allowance, WebApi? api}) => ProviderScope(
  overrides: [
    importsProvider.overrideWith((ref, id) async => const []),
    if (api != null)
      webApiProvider.overrideWithValue(api)
    else
      importAllowanceProvider.overrideWith((ref, id) async => allowance),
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
  test('the smaller of the trip and the person allowance is what is left', () {
    expect(_used(trip: 3).left, 2);
    expect(_used(trip: 1, person: 9).left, 1);
    expect(_used(trip: 7).left, 0);
    expect(_used(trip: 5, person: 10).spentText(en), en.importLimitTrip);
    expect(_used(trip: 1, person: 10).spentText(en), en.importLimitPerson);
  });

  test('an import tells the server which language the app is showing', () async {
    final asked = <String?>[];
    WebApi api(String Function()? language) => WebApi(
      () async => 'token-1',
      client: MockClient((r) async {
        asked.add(r.headers['Accept-Language']);
        return _json({'id': 'v1'}, 202);
      }),
      baseUrl: 'https://trips.test',
      language: language,
    );
    await api(() => 'pt').importLink('t1', 'https://www.tiktok.com/@a/video/1');
    await api(null).importLink('t1', 'https://www.tiktok.com/@a/video/1');
    expect(asked, ['pt', null]);
  });

  test('an unlimited trip, or a closed one, has no allowance to show', () async {
    Future<ImportAllowance?> read(Object? a) => _api((r) async => _json({'allowance': a})).importAllowance('t1');
    const row = {'tripUsed': 2, 'tripLimit': 5, 'personUsed': 2, 'personLimit': 10};
    expect(await read({...row, 'unlimited': true}), isNull);
    expect(await read(null), isNull);
    expect((await read({...row, 'unlimited': false}))!.left, 3);
  });

  test('a refusal is worded in the app\'s language', () async {
    for (final (code, text) in [
      ('import_limit_trip', en.importLimitTrip),
      ('import_limit_person', en.importLimitPerson),
      ('import_limit_app', en.importLimitApp),
    ]) {
      final api = _api((r) async => _json({'error': 'בעברית', 'code': code}, 403));
      try {
        await api.importLink('t1', 'https://x.test');
        fail('should have thrown');
      } on WebApiException catch (e) {
        expect(errorText(e, en), text);
      }
    }
  });

  testWidgets('imports show what is left', (tester) async {
    await tester.pumpWidget(_app(const ImportsScreen(tripId: 't1'), allowance: _used(trip: 3, person: 3)));
    await tester.pumpAndSettle();
    expect(find.text(he.importLeft(2)), findsOneWidget);
  });

  testWidgets('no banner without a limit', (tester) async {
    await tester.pumpWidget(_app(const ImportsScreen(tripId: 't1')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(ImportAllowanceBanner), matching: find.byType(Text)), findsNothing);
  });

  testWidgets('an older server that knows no limits changes nothing', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(body: ImportSheet(tripId: 't1')), api: _api((r) async => http.Response('', 405))));
    await tester.pumpAndSettle();
    expect(find.text(he.importFind), findsOneWidget);
  });

  testWidgets('with none left the sheet offers adding by hand', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(body: ImportSheet(tripId: 't1')), allowance: _used(trip: 5)));
    await tester.pumpAndSettle();
    expect(find.text(he.importLimitTrip), findsOneWidget);
    expect(find.text(he.importByHand), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text(he.importFind), findsNothing);
  });
}
