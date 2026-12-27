import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Sends counts to record_usage() in the database.
typedef SendUsage = Future<void> Function(Map<String, int> screens);

/// Counts how many times each screen is opened, and sends the totals when the app opens and when
/// it goes to the background. Only a screen's name is counted, never which trip it showed.
class UsageCounter with WidgetsBindingObserver {
  UsageCounter({required this.router, required this.send, required this.enabled});

  final GoRouter router;
  final SendUsage send;

  /// Signed in, and the person didn't turn it off.
  final bool Function() enabled;

  final _counts = <String, int>{};
  String? _screen;
  bool _sending = false;

  void start() {
    router.routerDelegate.addListener(_onRoute);
    WidgetsBinding.instance.addObserver(this);
    unawaited(flush());
  }

  void dispose() {
    router.routerDelegate.removeListener(_onRoute);
    WidgetsBinding.instance.removeObserver(this);
  }

  void _onRoute() {
    final config = router.routerDelegate.currentConfiguration;
    if (config.isEmpty) return;
    final screen = screenName(config.last.matchedLocation);
    if (screen == _screen) return;
    _screen = screen;
    if (screen != null && enabled()) _counts.update(screen, (n) => n + 1, ifAbsent: () => 1);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || state == AppLifecycleState.paused) unawaited(flush());
  }

  /// Sends what was counted. An empty call still says the app was opened today.
  Future<void> flush() async {
    if (!enabled()) {
      _counts.clear();
      return;
    }
    if (_sending) return;
    _sending = true;
    final batch = Map.of(_counts);
    _counts.clear();
    try {
      await send(batch);
    } catch (_) {
      // No signal: they go with the next call, if the app is still running.
      batch.forEach((screen, n) => _counts.update(screen, (m) => m + n, ifAbsent: () => n));
    } finally {
      _sending = false;
    }
  }
}

/// The name a location is counted under: `/t/<id>/map` is `map`. Null for the sign-in screen.
/// record_usage() drops names it doesn't know, so a new screen needs its name added there too.
@visibleForTesting
String? screenName(String location) {
  final parts = Uri.parse(location).pathSegments;
  if (parts.isEmpty) return 'trips';
  if (parts.first == 't') return parts.length > 2 ? parts[2] : null;
  return parts.first == 'sign-in' ? null : parts.first;
}
