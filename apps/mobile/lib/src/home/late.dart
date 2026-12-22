/// Running late: what moves when we stay longer, and whether the next booked stop is still in reach.
library;

import '../data/models.dart';
import '../timeline/timeline_screen.dart' show legBetween;
import 'trip_day.dart';

/// New times for one stop, and the ones it had, for undo.
typedef StopChange = ({String id, Map<String, Object?> to, Map<String, Object?> from});

/// Flights, transfers and stops with a document, such as a ticket, keep their time.
bool isBooked(ItineraryItem item, List<TripDocument> docs) =>
    item.kind == 'flight' || item.kind == 'transport' || docs.any((d) => d.itineraryItemId == item.id);

String _hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

class DelayPlan {
  const DelayPlan._({required this.delay, this.current, this.moves = const [], this.booked, this.rest = const [], this.leaveBy, required this.day});

  /// Staying [delay] longer at what is on now, or reaching the next stop that much later. Stops
  /// move together up to the first booked one; from there on the day goes as planned.
  factory DelayPlan(TripData data, DayPlan plan, DateTime day, Duration delay, List<TripDocument> docs) {
    final ahead = [for (final s in plan.queue) if (s.start != null) s];
    final at = ahead.indexWhere((s) => isBooked(s.item, docs));
    final moves = at < 0 ? ahead : ahead.sublist(0, at);
    final booked = at < 0 ? null : ahead[at];
    final from = moves.lastOrNull ?? plan.current;
    final way = booked == null || from == null ? null : legBetween(data.place(from.item.placeId), data.place(booked.item.placeId));
    return DelayPlan._(
      delay: delay,
      day: day,
      current: plan.current,
      moves: moves,
      booked: booked,
      rest: at < 0 ? const [] : ahead.sublist(at + 1),
      leaveBy: booked?.start!.subtract(Duration(minutes: way?.minutes ?? 0)),
    );
  }

  final DateTime day;
  final Duration delay;
  final DayStop? current;

  /// The stops that move, in order.
  final List<DayStop> moves;

  /// The first stop that can't move, and when to leave for it, by the straight-line estimate.
  final DayStop? booked;
  final DateTime? leaveBy;

  /// Stops after [booked], which stay as they are.
  final List<DayStop> rest;

  DateTime newStart(DayStop s) => s.start!.add(delay);

  /// The last moved stop would start after midnight.
  bool get pastMidnight => moves.isNotEmpty && !sameDay(newStart(moves.last), day);

  /// How long is left at the last stop before [booked]; when none moves, how long is left between
  /// the end of this one and having to leave.
  Duration? get room {
    final leave = leaveBy;
    if (leave == null) return null;
    if (moves.isNotEmpty) return leave.difference(newStart(moves.last));
    return current == null ? null : leave.difference(current!.end!.add(delay));
  }

  /// We wouldn't get to [booked] in time.
  bool get missed => switch (room) {
    null => false,
    final r => moves.isEmpty ? r.isNegative : r <= Duration.zero,
  };

  /// Less time at the last moved stop than was planned for it.
  bool get tight => missed || (moves.isNotEmpty && room != null && room! < moves.last.end!.difference(moves.last.start!));

  /// The day can move this far: every stop keeps its place in the order.
  bool get possible =>
      (moves.isNotEmpty || current != null) &&
      !pastMidnight &&
      (booked == null || moves.isEmpty || newStart(moves.last).isBefore(booked!.start!));

  StopChange? get _stay {
    final s = current;
    if (s == null) return null;
    return (
      id: s.item.id,
      to: {'duration_minutes': s.end!.difference(s.start!).inMinutes + delay.inMinutes},
      from: {'duration_minutes': s.item.durationMinutes},
    );
  }

  /// Everything moves.
  List<StopChange> get shift => [
    ?_stay,
    for (final s in moves) (id: s.item.id, to: {'start_time': _hhmm(newStart(s))}, from: {'start_time': s.item.startTime}),
  ];

  /// The next stop loses its time and stays on the day as an "any time" one; nothing else moves.
  List<StopChange> get skipNext => [
    ?_stay,
    (id: moves.first.item.id, to: {'start_time': null}, from: {'start_time': moves.first.item.startTime}),
  ];
}
