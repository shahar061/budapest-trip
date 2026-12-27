import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../l10n.dart';
import '../theme.dart';
import '../today/today_screen.dart' show formatDuration;
import '../widgets/async_view.dart';
import '../widgets/category.dart';
import 'note_sheet.dart';

/// One stop on the timeline, with its times in minutes since midnight.
class TimelineEntry {
  const TimelineEntry(this.item, this.place, this.start, this.end);

  final ItineraryItem item;
  final Place? place;

  /// Null for an "any time" item.
  final int? start;

  /// When both the start and the duration are known.
  final int? end;
}

class TimelineDay {
  const TimelineDay(this.day, this.timed, this.anytime);

  final DateTime day;

  /// By start time; equal times keep the schedule order.
  final List<TimelineEntry> timed;

  /// No start time, in schedule order.
  final List<TimelineEntry> anytime;

  bool get isEmpty => timed.isEmpty && anytime.isEmpty;
}

int _minutes(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

String clock(int minutes) {
  final m = minutes % 1440;
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

/// Splits each day into timed and any-time items, as the web app's timeline does.
List<TimelineDay> buildTimeline(TripData data) => [
  for (final day in data.trip.days)
    () {
      final entries = [
        for (final item in data.itemsOn(day))
          () {
            final start = item.startTime == null ? null : _minutes(item.startTime!);
            final end = start != null && item.durationMinutes != null ? start + item.durationMinutes! : null;
            return TimelineEntry(item, data.place(item.placeId), start, end);
          }(),
      ];
      final timed = entries.where((e) => e.start != null).toList();
      // List.sort isn't stable; break ties by the schedule order.
      timed.sort((a, b) => a.start != b.start ? a.start!.compareTo(b.start!) : a.item.sortOrder.compareTo(b.item.sortOrder));
      return TimelineDay(day, timed, entries.where((e) => e.start == null).toList());
    }(),
];

/// Straight-line distance between two places that have a location.
double straightMeters(Place a, Place b) {
  const rad = pi / 180;
  final dLat = (b.lat! - a.lat!) * rad;
  final dLng = (b.lng! - a.lng!) * rad;
  final h = pow(sin(dLat / 2), 2) + cos(a.lat! * rad) * cos(b.lat! * rad) * pow(sin(dLng / 2), 2);
  return 2 * 6371000 * asin(sqrt(h));
}

/// A walking or transit estimate between two places, from the straight-line distance (the web
/// app's rule: up to 1.8 km of streets is a walk, more is a tram or metro).
({bool walk, int meters, int minutes})? legBetween(Place? a, Place? b) {
  if (a == null || b == null || !a.hasLocation || !b.hasLocation || a.id == b.id) return null;
  final meters = straightMeters(a, b) * 1.3;
  if (meters < 50) return null;
  if (meters <= 1800) return (walk: true, meters: meters.round(), minutes: max(1, (meters / 75).round()));
  return (walk: false, meters: meters.round(), minutes: (10 + meters / 333).round());
}

String _distance(AppLocalizations l10n, int m) =>
    m < 1000 ? l10n.distMeters((m / 10).round() * 10) : l10n.distKm(oneDecimal(l10n, m / 1000));

/// One color per day, cycling.
const _dayColors = [Sunset.coral, Sunset.violet, Sunset.mint, Color(0xFF2348E0), Color(0xFFB7791F), Color(0xFFB02E8A)];

/// ציר זמן: the whole trip at a glance, day by day, read-only but for the notes, which open for editing.
class TimelineScreen extends ConsumerWidget {
  const TimelineScreen({super.key, required this.tripId, this.now});

  final String tripId;

  /// Fixed in tests; the clock otherwise.
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(tripDataProvider(tripId));
    final now = this.now ?? DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.timelineTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
            if (data.value case final d?)
              Text(
                '${d.trip.name} · ${DateFormat('d.M').format(d.trip.startDate)}–${DateFormat('d.M.yyyy').format(d.trip.endDate)}',
                style: const TextStyle(fontSize: 13, color: Sunset.muted),
              ),
          ],
        ),
      ),
      body: AsyncView(
        value: data,
        onRetry: () => ref.invalidate(tripDataProvider(tripId)),
        builder: (d) {
          final days = buildTimeline(d);
          final minutesNow = now.hour * 60 + now.minute;
          return RefreshIndicator(
            onRefresh: () => ref.refresh(tripDataProvider(tripId).future),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (days.every((x) => x.isEmpty))
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                      child: Text(context.l10n.timelineEmpty, style: const TextStyle(color: Sunset.muted)),
                    ),
                  ),
                for (final (i, day) in days.indexed)
                  SliverMainAxisGroup(
                    slivers: [
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _DayHeader(day: day, index: i, isToday: sameDay(day.day, now)),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
                        sliver: SliverList.list(
                          children: [
                            if (day.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(16),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(Sunset.radius),
                                  border: Border.all(color: Sunset.line),
                                ),
                                child: Text(context.l10n.timelineFreeDay, style: const TextStyle(color: Sunset.muted)),
                              ),
                            for (final (j, e) in day.timed.indexed) ...[
                              _Row(tripId: tripId, entry: e, color: _dayColors[i % _dayColors.length], past: sameDay(day.day, now) && (e.end ?? e.start!) < minutesNow),
                              if (j + 1 < day.timed.length) _Gap(prev: e, next: day.timed[j + 1]),
                            ],
                            if (day.anytime.isNotEmpty) ...[
                              if (day.timed.isNotEmpty) const SizedBox(height: 12),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                                child: Text(context.l10n.timelineAnytime, style: const TextStyle(fontWeight: FontWeight.w700, color: Sunset.muted, fontSize: 13)),
                              ),
                              for (final e in day.anytime) ...[
                                _Row(tripId: tripId, entry: e, color: _dayColors[i % _dayColors.length]),
                                const SizedBox(height: 8),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 60)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DayHeader extends SliverPersistentHeaderDelegate {
  const _DayHeader({required this.day, required this.index, required this.isToday});

  final TimelineDay day;
  final int index;
  final bool isToday;

  @override
  double get minExtent => 52;
  @override
  double get maxExtent => 52;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final color = _dayColors[index % _dayColors.length];
    final count = day.timed.length + day.anytime.length;
    return Container(
      color: Sunset.ground,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
            child: Text(context.l10n.dayInTrip(index + 1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
          ),
          const SizedBox(width: 10),
          Text(
            '${sentenceCase(context.l10n, weekdayName(context.l10n, day.day))} ${DateFormat('d.M').format(day.day)}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          if (isToday) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Sunset.sun, borderRadius: BorderRadius.circular(99)),
              child: Text(context.l10n.today, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
            ),
          ],
          const Spacer(),
          Text(count == 0 ? '' : context.l10n.timelineItems(count), style: const TextStyle(color: Sunset.muted, fontSize: 13)),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_DayHeader old) => old.day != day || old.isToday != isToday || old.index != index;
}

({Color bg, Color fg, IconData icon, String label}) _look(BuildContext context, TimelineEntry e) {
  if (e.place case final p?) {
    final l = categoryLook(p.category);
    return (bg: l.bg, fg: l.fg, icon: l.icon, label: p.category.label(context.l10n));
  }
  return switch (e.item.kind) {
    'flight' => (bg: Sunset.ink, fg: Colors.white, icon: Icons.flight_rounded, label: context.l10n.kindFlight),
    'lodging' => (bg: Sunset.violetTint, fg: Sunset.violet, icon: Icons.hotel_rounded, label: context.l10n.kindLodging),
    'transport' => (bg: Sunset.sun, fg: Sunset.ink, icon: Icons.directions_bus_rounded, label: context.l10n.kindTransport),
    _ => (bg: Sunset.sun, fg: Sunset.ink, icon: Icons.sticky_note_2_rounded, label: context.l10n.kindNote),
  };
}

class _Row extends StatelessWidget {
  const _Row({required this.tripId, required this.entry, required this.color, this.past = false});

  final String tripId;
  final TimelineEntry entry;
  final Color color;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final note = entry.item.kind == 'note' ? entry.item : null;
    final look = _look(context, entry);
    final title = entry.place?.name ?? entry.item.title ?? context.l10n.timelineDeletedPlace;
    final details = [look.label, if (entry.item.durationMinutes case final d?) formatDuration(context.l10n, d)].join(' · ');
    final row = Opacity(
      opacity: past ? 0.55 : 1,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: note == null ? Colors.white : Sunset.sunTint,
          borderRadius: BorderRadius.circular(Sunset.radius),
          border: BorderDirectional(start: BorderSide(color: color, width: 4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (entry.start != null)
              SizedBox(
                width: 50,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(clock(entry.start!), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    if (entry.end != null) Text(clock(entry.end!), style: const TextStyle(color: Sunset.muted, fontSize: 12)),
                  ],
                ),
              ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: look.bg, borderRadius: BorderRadius.circular(12)),
              child: Icon(past ? Icons.check_rounded : look.icon, color: look.fg, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text(details, style: const TextStyle(color: Sunset.muted, fontSize: 12)),
                  if (entry.place?.address case final a?)
                    Text(a, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Sunset.muted, fontSize: 12)),
                  if (note?.notes case final d?)
                    Padding(padding: const EdgeInsets.only(top: 4), child: Text(d, style: const TextStyle(fontSize: 13))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (note == null) return row;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showNoteSheet(context, tripId, day: note.day, note: note),
        child: row,
      ),
    );
  }
}

/// Between two timed stops: the way there, the free time, and a warning when it's too tight.
class _Gap extends StatelessWidget {
  const _Gap({required this.prev, required this.next});

  final TimelineEntry prev;
  final TimelineEntry next;

  @override
  Widget build(BuildContext context) {
    final leg = legBetween(prev.place, next.place);
    final free = prev.end == null ? null : next.start! - prev.end!;
    final line = const BorderDirectional(start: BorderSide(color: Sunset.line, width: 2));
    if (leg == null && (free == null || free < 15)) {
      return Container(height: 10, margin: const EdgeInsetsDirectional.only(start: 24), decoration: BoxDecoration(border: line));
    }
    final tight = leg != null && free != null && free < leg.minutes;
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 24),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 0, 6),
      decoration: BoxDecoration(border: line),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leg != null)
            Row(
              children: [
                Icon(leg.walk ? Icons.directions_walk_rounded : Icons.tram_rounded, size: 15, color: tight ? Sunset.coralInk : Sunset.muted),
                const SizedBox(width: 4),
                Text(
                  '${leg.walk ? context.l10n.timelineWalk(leg.minutes, _distance(context.l10n, leg.meters)) : context.l10n.timelineTransit(leg.minutes, _distance(context.l10n, leg.meters))}'
                  '${tight ? context.l10n.timelineTight : ''}',
                  style: TextStyle(fontSize: 12, color: tight ? Sunset.coralInk : Sunset.muted, fontWeight: tight ? FontWeight.w700 : null),
                ),
              ],
            ),
          if (free != null && free >= 15)
            Text(context.l10n.timelineFree(formatDuration(context.l10n, free)), style: const TextStyle(fontSize: 12, color: Sunset.muted)),
        ],
      ),
    );
  }
}
