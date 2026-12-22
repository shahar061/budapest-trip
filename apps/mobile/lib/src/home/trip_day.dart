/// What the clock says about a trip: before, during or after it, and on a trip day what is
/// happening now and what comes next. Pure, so it can be tested without a screen.
library;

import '../data/models.dart';

enum TripPhase { before, during, after }

/// Before this hour a late night still belongs to the day before.
const _nightEnds = 4;

/// A stop this early pulls its own day forward, so a 06:00 flight shows at 03:00.
const _earlyStart = 8;

DateTime _dateOf(DateTime t) => DateTime(t.year, t.month, t.day);

DateTime _at(DateTime day, String hhmm) {
  final p = hhmm.split(':');
  return DateTime(day.year, day.month, day.day, int.parse(p[0]), int.parse(p[1]));
}

/// The trip's phase, and which of its days it is while it is on.
({TripPhase phase, DateTime day}) tripMoment(TripData data, DateTime now) {
  final trip = data.trip;
  var day = _dateOf(now);
  if (day.isBefore(trip.startDate)) return (phase: TripPhase.before, day: trip.startDate);
  if (now.hour < _nightEnds && day.isAfter(trip.startDate)) {
    final early = data.itemsOn(day).any((i) => i.startTime != null && int.parse(i.startTime!.split(':')[0]) < _earlyStart);
    if (!early) day = DateTime(day.year, day.month, day.day - 1);
  }
  if (day.isAfter(trip.endDate)) return (phase: TripPhase.after, day: trip.endDate);
  return (phase: TripPhase.during, day: day);
}

/// One stop with its times. [start] is null for an "any time" stop.
class DayStop {
  const DayStop(this.item, this.start, this.end);

  final ItineraryItem item;
  final DateTime? start;

  /// The planned end, or a guess (an hour, or the next stop's start) when there is no duration.
  final DateTime? end;
}

class DayPlan {
  const DayPlan({required this.total, this.current, this.previous, this.behind = const [], this.queue = const []});

  /// How many stops the day has in all.
  final int total;
  final DayStop? current;

  /// The stop left last, where the way to the next one starts when nothing is on now.
  final DayStop? previous;

  /// Every stop already left, in order; [previous] is the last.
  final List<DayStop> behind;

  /// What is still ahead: timed stops in order, then the "any time" ones.
  final List<DayStop> queue;

  DayStop? get next => queue.firstOrNull;
  bool get isEmpty => total == 0;

  /// Everything is behind us.
  bool get isOver => total > 0 && current == null && queue.isEmpty;

  /// Nothing has started yet.
  bool get notStarted => current == null && previous == null && queue.isNotEmpty;
}

/// Reads [day]'s stops against the clock. [done] holds the ids of stops marked as finished early.
DayPlan planDay(TripData data, DateTime day, DateTime now, {Set<String> done = const {}}) {
  final items = data.itemsOn(day);
  final timed = [for (final i in items) if (i.startTime != null) i];
  // Dart's sort isn't stable; equal times keep the schedule's order.
  timed.sort((a, b) {
    final byTime = a.startTime!.compareTo(b.startTime!);
    return byTime != 0 ? byTime : a.sortOrder.compareTo(b.sortOrder);
  });

  final stops = <DayStop>[];
  for (final (n, item) in timed.indexed) {
    final start = _at(day, item.startTime!);
    DateTime end;
    if (item.durationMinutes case final minutes?) {
      end = start.add(Duration(minutes: minutes));
    } else {
      end = start.add(const Duration(hours: 1));
      final following = n + 1 < timed.length ? _at(day, timed[n + 1].startTime!) : null;
      if (following != null && following.isAfter(start) && following.isBefore(end)) end = following;
    }
    stops.add(DayStop(item, start, end));
  }

  DayStop? current;
  final behind = <DayStop>[];
  final queue = <DayStop>[];
  for (final s in stops) {
    if (done.contains(s.item.id)) {
      behind.add(s);
    } else if (s.start!.isAfter(now)) {
      queue.add(s);
    } else if (s.end!.isAfter(now)) {
      // Two at once: the one that started last is where we are.
      current = s;
    } else {
      behind.add(s);
    }
  }
  // Late in the evening an "any time" stop isn't going to happen any more.
  final late = now.hour >= 22 || !sameDay(now, day);
  if (!late) {
    for (final i in items) {
      if (i.startTime == null && !done.contains(i.id)) queue.add(DayStop(i, null, null));
    }
  }
  return DayPlan(total: items.length, current: current, previous: behind.lastOrNull, behind: behind, queue: queue);
}

/// The hotel we sleep in on the night that starts on [day].
Stay? hotelOn(List<Stay> stays, DateTime day) => stays.where((s) => s.isHotel && s.coversNight(day)).firstOrNull;

/// The documents a trip day needs: those dated that day or linked to one of its stops or to that
/// day's check-in, undated flights on the first and last day, passports and insurance on the first.
List<TripDocument> documentsFor(TripData data, List<TripDocument> docs, List<Stay> stays, DateTime day) {
  final trip = data.trip;
  final first = sameDay(day, trip.startDate);
  final last = sameDay(day, trip.endDate);
  final stops = {for (final i in data.itemsOn(day)) i.id};
  final checkIns = {for (final s in stays) if (sameDay(s.checkIn, day)) s.id};
  return [
    for (final d in docs)
      if (d.relevantOn != null
          ? sameDay(d.relevantOn!, day)
          : stops.contains(d.itineraryItemId) ||
                checkIns.contains(d.stayId) ||
                (d.kind == DocumentKind.flight && (first || last)) ||
                (first && (d.kind == DocumentKind.passport || d.kind == DocumentKind.insurance)))
        d,
  ];
}
