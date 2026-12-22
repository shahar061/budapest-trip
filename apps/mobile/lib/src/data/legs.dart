import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';
import 'offline_cache.dart';
import 'providers.dart';

/// Which route to ask for. Equal queries share one answer, here and in the server's cache.
/// [arrive] is an ISO time with its offset, for transit only.
typedef LegQuery = ({String tripId, double fromLat, double fromLng, double toLat, double toLng, TravelMode mode, String? arrive});

/// Up to this straight-line distance a leg is walked unless the plan says otherwise, as
/// WALK_SUGGEST_METERS in packages/core.
const walkSuggestMeters = 1200;

/// "2027-03-14T13:30:00+01:00": the server wants the offset spelled out.
String isoWithOffset(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  final off = t.timeZoneOffset;
  final m = off.inMinutes.abs();
  return '${isoDay(t)}T${two(t.hour)}:${two(t.minute)}:00${off.isNegative ? '-' : '+'}${two(m ~/ 60)}:${two(m % 60)}';
}

/// A route between two stops (`RouteLeg` in packages/core), as much of it as הטיול shows.
class RouteLeg {
  const RouteLeg({required this.mode, required this.duration, this.departure, this.lines = const [], this.credits = const []});

  factory RouteLeg.fromJson(Map<String, dynamic> j) => RouteLeg(
    mode: TravelMode.parse(j['mode'] as String?) ?? TravelMode.walk,
    duration: Duration(seconds: (j['durationSec'] as num).round()),
    departure: DateTime.tryParse(j['departure'] as String? ?? '')?.toLocal(),
    lines: [
      for (final s in (j['sections'] as List?) ?? const [])
        if (s is Map && s['line'] is Map && ((s['line'] as Map)['name'] as String? ?? '').isNotEmpty) (s['line'] as Map)['name'] as String,
    ],
    credits: [
      for (final a in (j['attributions'] as List?) ?? const [])
        if (a is Map && a['text'] is String) (text: a['text'] as String, href: a['href'] as String?),
    ],
  );

  final TravelMode mode;
  final Duration duration;

  /// When to set out, for transit, which runs on a timetable.
  final DateTime? departure;

  /// The lines ridden, in order. Empty when it turned out to be a walk.
  final List<String> lines;

  /// Data credits the provider asks to show next to transit results.
  final List<({String text, String? href})> credits;

  int get minutes => (duration.inSeconds / 60).ceil();

  /// When to leave to be there by [start].
  DateTime leaveBy(DateTime start) {
    final d = departure;
    return d != null && d.isBefore(start) ? d : start.subtract(Duration(minutes: minutes));
  }
}

/// The route for a leg, from the web app's API (it holds the key and counts the free quota). The
/// last answer is kept on the phone, so the leave-by time stays without signal. Null when there is
/// no route or no answer: the screen then falls back to its own estimate. It never marks the app
/// offline, since a used-up quota is no lost connection.
final legProvider = FutureProvider.autoDispose.family<RouteLeg?, LegQuery>((ref, q) async {
  final user = ref.watch(currentUserIdProvider);
  final cache = ref.read(offlineCacheProvider);
  String at(double v) => v.toStringAsFixed(6);
  final from = '${at(q.fromLat)},${at(q.fromLng)}';
  final to = '${at(q.toLat)},${at(q.toLng)}';
  final key = 'leg-${q.tripId}-${q.mode.name}-$from-$to-${q.arrive ?? ''}';

  RouteLeg? parse(Object? json) => json is Map ? RouteLeg.fromJson(Map<String, dynamic>.from(json)) : null;
  try {
    final json = await ref.read(webApiProvider).route(q.tripId, from: from, to: to, mode: q.mode.name, arrive: q.arrive);
    final leg = parse(json);
    if (user != null && leg != null) await cache.write(user, key, json);
    return leg;
  } catch (_) {
    return user == null ? null : parse(await cache.read(user, key));
  }
});
