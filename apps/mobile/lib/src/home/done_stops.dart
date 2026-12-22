import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import '../notifications/countdown_service.dart' show prefsProvider;

/// Stops marked "סיימנו" before their planned end, so הטיול moves on to the next one. Kept on this
/// phone only. A mark belongs to the stop on its day: moved to another day, the stop is open again.
class DoneStops extends Notifier<Set<String>> {
  static const _key = 'done-stops';

  /// Marks are only read on their own day; a long trip still fits.
  static const _keep = 100;

  static String _mark(ItineraryItem item) => '${isoDay(item.day)}|${item.id}';

  @override
  Set<String> build() => {...?ref.read(prefsProvider).getStringList(_key)};

  void set(ItineraryItem item, bool done) {
    final next = {...state}..remove(_mark(item));
    if (done) next.add(_mark(item));
    state = next;
    final list = next.toList();
    ref.read(prefsProvider).setStringList(_key, list.length > _keep ? list.sublist(list.length - _keep) : list);
  }

  /// The ids marked done on [day].
  static Set<String> on(Set<String> marks, DateTime day) {
    final prefix = '${isoDay(day)}|';
    return {for (final m in marks) if (m.startsWith(prefix)) m.substring(prefix.length)};
  }
}

final doneStopsProvider = NotifierProvider<DoneStops, Set<String>>(DoneStops.new);
