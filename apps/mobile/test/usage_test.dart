import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:trips/src/notifications/countdown_service.dart' show prefsProvider;
import 'package:trips/src/router.dart';
import 'package:trips/src/usage/crash_reports.dart';
import 'package:trips/src/usage/share_usage.dart';
import 'package:trips/src/usage/usage_counter.dart';

GoRoute _page(String path, [List<RouteBase> routes = const []]) =>
    GoRoute(path: path, builder: (context, state) => const SizedBox(), routes: routes);

SentryEvent _event(Object error) => SentryEvent(
  throwable: error,
  exceptions: [SentryException(type: '${error.runtimeType}', value: '$error', throwable: error)],
  message: SentryMessage('$error'),
  user: SentryUser(id: 'u1', email: 'dana@example.com'),
  breadcrumbs: [Breadcrumb(message: '/t/123/map')],
);

void main() {
  group('usage counts', () {
    late GoRouter router;
    late List<Map<String, int>> sent;
    late bool enabled;
    late bool offline;
    late UsageCounter counter;

    Future<void> open(WidgetTester tester) async {
      sent = [];
      enabled = true;
      offline = false;
      router = GoRouter(
        initialLocation: '/',
        routes: [
          _page('/'),
          _page('/sign-in'),
          _page('/settings', [_page('blocked')]),
          GoRoute(
            path: '/t/:tripId',
            redirect: (context, state) => state.uri.path == '/t/7' ? '/t/7/home' : null,
            routes: [
              _page('expenses'),
              _page('imports', [_page(':importId')]),
              StatefulShellRoute.indexedStack(
                builder: (context, state, shell) => shell,
                branches: [
                  StatefulShellBranch(routes: [_page('home')]),
                  StatefulShellBranch(routes: [_page('map')]),
                ],
              ),
            ],
          ),
        ],
      );
      counter = UsageCounter(
        router: router,
        enabled: () => enabled,
        send: (screens) async {
          if (offline) throw const SocketException('no signal');
          sent.add(screens);
        },
      )..start();
      addTearDown(counter.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
    }

    testWidgets('sends screen names, never which trip', (tester) async {
      await open(tester);
      expect(sent, [<String, int>{}], reason: 'opening the app counts even before any screen');
      sent.clear();
      for (final location in ['/t/7', '/t/7/map', '/t/7/home']) {
        router.go(location);
        await tester.pumpAndSettle();
      }
      unawaited(router.push('/t/7/expenses'));
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      unawaited(router.push('/t/7/imports/abc'));
      await tester.pumpAndSettle();
      await counter.flush();
      expect(sent.single, {'trips': 1, 'home': 3, 'map': 1, 'expenses': 1, 'imports': 1});
    });

    testWidgets('keeps the counts while there is no signal', (tester) async {
      await open(tester);
      sent.clear();
      offline = true;
      await counter.flush();
      router.go('/settings');
      await tester.pumpAndSettle();
      offline = false;
      await counter.flush();
      expect(sent.single, {'trips': 1, 'settings': 1});
      await counter.flush();
      expect(sent.last, isEmpty);
    });

    testWidgets('sends nothing when switched off, not even later', (tester) async {
      await open(tester);
      sent.clear();
      enabled = false;
      router.go('/t/7/map');
      await tester.pumpAndSettle();
      await counter.flush();
      expect(sent, isEmpty);
      enabled = true;
      await counter.flush();
      expect(sent.single, isEmpty);
    });

    test('the database knows every screen of the app', () {
      final sql = File('../../supabase/migrations/20261230000000_usage_counts.sql').readAsStringSync();
      final names = <String>{};
      void walk(List<RouteBase> routes, String at) {
        for (final r in routes) {
          var path = at;
          if (r is GoRoute) {
            path = r.path.startsWith('/') ? r.path : '$at/${r.path}';
            if (screenName(path) case final name?) names.add(name);
          }
          walk(r.routes, path);
        }
      }

      walk(buildRouter(signedIn: () => true).configuration.routes, '');
      expect(names, containsAll(['trips', 'map', 'expenses']));
      for (final name in names) {
        expect(sql, contains("'$name'"), reason: 'record_usage() would drop "$name"');
      }
    });
  });

  group('crash reports', () {
    test('leave out who it was and what the data said', () {
      final e = cleanReport(_event(const FormatException('Unexpected character', '{"name":"Dana"}')), Hint())!;
      expect(e.toJson().toString(), isNot(anyOf(contains('Dana'), contains('dana@'), contains('/t/123'))));
      expect(e.exceptions!.single.type, 'FormatException');

      final db = cleanReport(_event(const PostgrestException(message: 'Dana', code: '23505', details: 'Key (email)=(dana@example.com)')), Hint())!;
      expect(db.exceptions!.single.value, 'code 23505');

      final drawing = _event(FlutterError('Text("Dana") overflowed'));
      drawing.contexts['flutter_error_details'] = {'information': 'Text("Dana")'};
      expect(cleanReport(drawing, Hint())!.toJson().toString(), isNot(contains('Dana')));
    });

    test('keep messages that are about code', () {
      expect(cleanReport(_event(StateError('No element')), Hint())!.exceptions!.single.value, 'Bad state: No element');
    });

    test('skip a lost connection', () {
      expect(cleanReport(_event(const SocketException('Failed host lookup')), Hint()), isNull);
      expect(cleanReport(_event(TimeoutException('slow')), Hint()), isNull);
    });

    test('are set to send crashes only', () {
      final o = SentryFlutterOptions();
      configureCrashReports(o);
      expect(o.sendDefaultPii, isFalse);
      expect(o.tracesSampleRate, isNull);
      expect(o.replay.sessionSampleRate, isNull);
      expect(o.attachScreenshot || o.attachViewHierarchy || o.enableAutoSessionTracking || o.enableAutoNativeBreadcrumbs, isFalse);
    });
  });

  test('sharing is on until turned off, and stays off', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final box = ProviderContainer(overrides: [prefsProvider.overrideWithValue(prefs)]);
    addTearDown(box.dispose);
    expect(box.read(shareUsageProvider), isTrue);
    await box.read(shareUsageProvider.notifier).set(false);
    expect(sharesUsage(prefs), isFalse);
  });
}
