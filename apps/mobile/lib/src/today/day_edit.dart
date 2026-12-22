/// Editing a day: which part of it each stop is in, and what changes when one is moved. Pure, so
/// it can be tested without a screen.
library;

import '../data/models.dart';
import '../home/late.dart' show StopChange;

int minutesOf(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

String hhmmOf(int minutes) => '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

/// The latest start a stop can be given.
const lastStart = 23 * 60 + 45;

/// How long a stop takes when nobody said.
const _guess = 60;

/// A day's stops by part, in order. A stop with a time is where its time says; one without is where
/// it was put, or else with the stop before it.
Map<DayPart, List<ItineraryItem>> partsOf(List<ItineraryItem> items) {
  final parts = {for (final p in DayPart.values) p: <ItineraryItem>[]};
  final sorted = [...items]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  var part = DayPart.morning;
  for (final item in sorted) {
    part = item.startTime == null ? item.dayPart ?? part : DayPart.at(minutesOf(item.startTime!));
    parts[part]!.add(item);
  }
  return parts;
}

/// The day's stops as they are shown: morning first.
List<ItineraryItem> inOrder(List<ItineraryItem> items) => partsOf(items).values.expand((l) => l).toList();

/// Where in its part a stop starting at [start] goes: before the first later one, else last.
int slotFor(List<ItineraryItem> part, String? start) {
  final later = start == null ? -1 : part.indexWhere((i) => i.startTime != null && i.startTime!.compareTo(start) > 0);
  return later < 0 ? part.length : later;
}

/// Drops [item] at [index] in a [part] of the day whose stops are [items]. If it had a time that
/// doesn't fit there, it gets one that does: when the stop before it ends, or when the part starts.
List<ItineraryItem> dropStop(List<ItineraryItem> items, ItineraryItem item, DayPart part, int index) {
  final flat = _insert(items, item, part, index);
  final at = flat.indexWhere((i) => i.id == item.id);
  final start = item.startTime == null ? null : minutesOf(item.startTime!);
  if (start == null) return _settle(flat, item.copyWith(dayPart: part));

  final before = flat.take(at).where((i) => i.startTime != null).lastOrNull;
  final after = flat.skip(at + 1).where((i) => i.startTime != null).firstOrNull;
  final free = before == null ? 0 : minutesOf(before.startTime!) + (before.durationMinutes ?? _guess);
  final next = after == null ? null : minutesOf(after.startTime!);
  if (DayPart.at(start) == part && start >= free && (next == null || start < next)) {
    return _settle(flat, item.copyWith(dayPart: part));
  }
  var time = free > part.usual ? free : part.usual;
  if (next != null && time >= next) {
    final justBefore = next - (item.durationMinutes ?? _guess);
    time = justBefore > free ? justBefore : free;
  }
  time = (time / 15).ceil() * 15;
  if (time > lastStart) time = lastStart;
  return _settle(flat, item.copyWith(startTime: () => hhmmOf(time), dayPart: DayPart.at(time)));
}

/// Puts [item], with the time, length and part it now has, where it belongs on the day whose stops
/// are [items]. It keeps its place when neither its time nor its part changed.
List<ItineraryItem> placeStop(List<ItineraryItem> items, ItineraryItem item, DayPart part) {
  final parts = partsOf(items);
  final now = parts[part]!;
  final old = now.indexWhere((i) => i.id == item.id);
  final others = now.where((i) => i.id != item.id).toList();
  final stays = old >= 0 && now[old].startTime == item.startTime;
  final moved = item.copyWith(dayPart: part);
  return _settle(_insert(items, moved, part, stays ? old : slotFor(others, item.startTime)), moved);
}

/// The day as shown, with [item] at [index] of [part]. Every stop without a time is pinned to the
/// part it is shown in, so it doesn't follow the one before it when that moves.
List<ItineraryItem> _insert(List<ItineraryItem> items, ItineraryItem item, DayPart part, int index) => [
  for (final MapEntry(key: p, value: list) in partsOf(items).entries)
    ...[
      for (final i in list)
        if (i.id != item.id) i.startTime == null ? i.copyWith(dayPart: p) : i,
    ]..insertAll(p == part ? index : 0, [if (p == part) item]),
];

/// Gives [item] a sort order between its neighbors, or numbers the whole day afresh when the saved
/// orders don't follow what is shown.
List<ItineraryItem> _settle(List<ItineraryItem> flat, ItineraryItem item) {
  final at = flat.indexWhere((i) => i.id == item.id);
  final before = at == 0 ? null : flat[at - 1].sortOrder;
  final after = at == flat.length - 1 ? null : flat[at + 1].sortOrder;
  final order = before == null
      ? (after == null ? 1000.0 : after - 1000)
      : after == null
      ? before + 1000
      : (before + after) / 2;
  // Unmoved between the same neighbors: keep the order it had.
  final kept = (before == null || before < item.sortOrder) && (after == null || item.sortOrder < after);
  final list = [...flat]..[at] = item.copyWith(sortOrder: kept ? null : order);
  for (var i = 1; i < list.length; i++) {
    if (list[i - 1].sortOrder >= list[i].sortOrder) {
      return [for (final (n, x) in list.indexed) x.copyWith(sortOrder: 1000.0 * (n + 1))];
    }
  }
  return list;
}

/// What to write so that [before] becomes [after], with the old values for undo.
List<StopChange> changesBetween(Iterable<ItineraryItem> before, Iterable<ItineraryItem> after) {
  final old = {for (final i in before) i.id: i};
  final changes = <StopChange>[];
  for (final b in after) {
    final a = old[b.id];
    if (a == null) continue;
    final was = _row(a);
    final to = _row(b)..removeWhere((k, v) => was[k] == v);
    // Only the part is edited in the details, so the map differs exactly when the part does.
    if (a.dayPart != b.dayPart) to['details'] = b.details;
    if (to.isNotEmpty) changes.add((id: b.id, to: to, from: {for (final k in to.keys) k: k == 'details' ? a.details : was[k]}));
  }
  return changes;
}

Map<String, Object?> _row(ItineraryItem i) => {
  'day': isoDay(i.day),
  'sort_order': i.sortOrder,
  'start_time': i.startTime,
  'duration_minutes': i.durationMinutes,
};
