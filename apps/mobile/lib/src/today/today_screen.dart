import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../add/add_to_day_sheet.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../data/weather.dart';
import '../home/late.dart' show StopChange;
import '../home/trip_day.dart' show planDay;
import '../l10n.dart';
import '../place/place_actions.dart' show undoWindow;
import '../theme.dart';
import '../timeline/note_sheet.dart';
import '../timeline/timeline_screen.dart' show clock;
import '../travelers/added_by.dart';
import '../trips/trips_screen.dart';
import '../weather/weather_look.dart';
import '../weather/weather_sheet.dart';
import '../widgets/add_button.dart';
import '../widgets/async_view.dart';
import 'day_edit.dart';
import 'stop_sheet.dart';
import 'trip_hero.dart';

/// לו״ז: the day's plan, with a "next up" card on today's date.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key, required this.tripId, this.now});

  final String tripId;

  /// For tests; defaults to the device clock.
  final DateTime? now;

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  DateTime? _selected;

  /// Stops moved here whose new place isn't in the loaded trip yet, so they don't jump back while
  /// it is being saved.
  final _moved = <String, ItineraryItem>{};

  /// Saves run one after the other, in the order the moves were made.
  Future<void> _saves = Future.value();

  DateTime get _now => widget.now ?? DateTime.now();

  /// Today if the trip is on, else its first day.
  DateTime _defaultDay(Trip trip) => trip.days.firstWhere((d) => sameDay(d, _now), orElse: () => trip.days.first);

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(tripDataProvider(widget.tripId));
    return Scaffold(
      body: AsyncView(
        value: data,
        onRetry: () => ref.invalidate(tripDataProvider(widget.tripId)),
        builder: (loaded) {
          final hidden = ref.watch(hiddenStopsProvider);
          final data = TripData(
            trip: loaded.trip,
            places: loaded.places,
            items: [for (final i in loaded.items) if (!hidden.contains(i.id)) _moved[i.id] ?? i],
          );
          final days = data.trip.days;
          final day = _selected ?? _defaultDay(data.trip);
          final index = days.indexWhere((d) => sameDay(d, day));
          final parts = partsOf(data.itemsOn(day));
          final items = [for (final l in parts.values) ...l];
          final isToday = sameDay(day, _now);
          final next = isToday ? _nextUp(items) : null;
          final weather = ref.watch(tripWeatherProvider(widget.tripId));
          final forecast = weather.on(day);
          final anyForecast = days.any((d) => weather.day(d) != null);
          // Just before midnight nothing has started, so this has every timed stop with its end.
          final times = {for (final s in planDay(data, day, day.subtract(const Duration(minutes: 1))).queue) s.item.id: s};
          StopWeather? weatherAt(ItineraryItem item) =>
              _stateOf(item, next, isToday) == _StopState.done ? null : weather.during(data, item, times[item.id]?.start, times[item.id]?.end);
          void openWeather() => showWeatherSheet(context, tripId: widget.tripId, day: day);

          return WithAddButton(
            label: context.l10n.noteAdd(index + 1),
            onPressed: () => showAddToDaySheet(context, tripId: widget.tripId, day: day),
            child: RefreshIndicator(
            onRefresh: () {
              ref.invalidate(cityForecastProvider);
              return ref.refresh(tripDataProvider(widget.tripId).future);
            },
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: TripHero(
                    trip: data.trip,
                    title: switch (data.trip.destination) {
                      final city? => context.l10n.todayTitleIn(index + 1, city),
                      null => context.l10n.dayInTrip(index + 1),
                    },
                    subtitle: '${context.l10n.weekdayShort(shortWeekday(context.l10n, day))} · ${DateFormat('d.M').format(day)}',
                    now: _now,
                    strip: _DayStrip(days: days, selected: day, onSelect: (d) => setState(() => _selected = d), weather: anyForecast ? weather : null),
                    stripHeight: anyForecast ? weatherStripHeight : 68,
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  sliver: SliverList.list(
                    children: [
                      if (forecast.length > 1) ...[
                        Row(
                          children: [
                            for (final (i, c) in forecast.indexed) ...[
                              if (i > 0) const SizedBox(width: 12),
                              Expanded(child: _CityWeather(name: c.city.name, day: c.weather, morning: i == 0, onTap: openWeather)),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                      ] else if (forecast.isNotEmpty) ...[
                        DayWeatherBar(day: forecast.first.weather, hour: isToday ? _now.hour : 0, onTap: openWeather),
                        const SizedBox(height: 12),
                      ],
                      if (next != null) _NextUpCard(title: data.itemTitle(next), item: next, now: _now),
                      if (items.isEmpty) const _EmptyDay(),
                    ],
                  ),
                ),
                if (items.isNotEmpty) _dayList(data, day, parts, items, next, isToday, weatherAt),
                const SliverToBoxAdapter(child: SizedBox(height: WithAddButton.clearance)),
              ],
            ),
            ),
          );
        },
      ),
    );
  }

  /// The day in its three parts. Stops are dragged between them; everything else stays put.
  Widget _dayList(
    TripData data,
    DateTime day,
    Map<DayPart, List<ItineraryItem>> parts,
    List<ItineraryItem> items,
    ItineraryItem? next,
    bool isToday,
    StopWeather? Function(ItineraryItem) weatherAt,
  ) {
    final rows = _rowsOf(parts, items, isToday: isToday);
    Widget rowAt(int i) {
      switch (rows[i]) {
        case _PartRow(:final part):
          return _PartHeader(part: part);
        case _EmptyRow(:final part):
          return _EmptyPart(onTap: () => showAddToDaySheet(context, tripId: widget.tripId, day: day, part: part));
        case _GapRow(:final gap):
          return _GapButton(gap: gap, onTap: () => showAddToDaySheet(context, tripId: widget.tripId, day: day, gap: gap));
        case _LegRow(:final mode):
          return _Leg(mode: mode);
        case _ItemRow(:final item, :final part, :final close):
          final handle = _DragHandle(index: i);
          return Padding(
            padding: EdgeInsets.only(top: close ? 0 : 10),
            child: ReorderableDelayedDragStartListener(
              index: i,
              child: AddedByMark(
                tripId: widget.tripId,
                userId: item.addedBy,
                child: item.kind == 'note'
                  ? _NoteTile(
                      note: item,
                      state: _stateOf(item, next, isToday),
                      weather: weatherAt(item),
                      onTap: () => showNoteSheet(context, widget.tripId, day: item.day, note: item),
                      handle: handle,
                    )
                  : _StopTile(
                      // Notes sit between the stops and aren't counted.
                      number: items.takeWhile((x) => x.id != item.id).where((x) => x.kind != 'note').length + 1,
                      title: data.itemTitle(item),
                      subtitle: _subtitle(data, item),
                      state: _stateOf(item, next, isToday),
                      weather: weatherAt(item),
                      onTap: () => _editStop(data, item, part),
                      handle: handle,
                    ),
              ),
            ),
          );
      }
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverReorderableList(
        itemCount: rows.length,
        itemBuilder: (context, i) => KeyedSubtree(key: ValueKey(rows[i].key), child: rowAt(i)),
        onReorderStart: (_) => HapticFeedback.mediumImpact(),
        proxyDecorator: (child, i, animation) => _Lifted(
          animation: animation,
          top: (rows[i] as _ItemRow).close ? 0 : 10,
          child: child,
        ),
        onReorderItem: (from, to) => _drop(data, day, rows, from, to),
      ),
    );
  }

  /// What the day's list shows: each part's name, then its stops with the way to each and the free
  /// time between them, or an invitation when it has none.
  List<_Row> _rowsOf(Map<DayPart, List<ItineraryItem>> parts, List<ItineraryItem> items, {required bool isToday}) {
    final rows = <_Row>[];
    var n = 0;
    for (final MapEntry(key: part, value: list) in parts.entries) {
      rows.add(_PartRow(part));
      for (final item in list) {
        final gap = _gapBefore(items, n, isToday: isToday);
        final gapHere = gap != null && DayPart.at(gap.start) == part;
        if (gapHere) rows.add(_GapRow(gap));
        // The way from the stop before, also when that was in an earlier part.
        final leg = n > 0 ? item.travelMode : null;
        if (leg != null) rows.add(_LegRow(leg, item));
        rows.add(_ItemRow(item, part, close: leg != null));
        n++;
      }
      // Free time that starts in this part and ends in a later one.
      final gap = n == 0 || n == items.length ? null : _gapBefore(items, n, isToday: isToday);
      if (gap != null && DayPart.at(gap.start) == part) {
        rows.add(_GapRow(gap));
      } else if (list.isEmpty) {
        rows.add(_EmptyRow(part));
      }
    }
    return rows;
  }

  void _drop(TripData data, DateTime day, List<_Row> rows, int from, int to) {
    final item = (rows[from] as _ItemRow).item;
    List<String> layout(List<_Row> list) => [
      for (final r in list)
        if (r is _PartRow || r is _ItemRow) r.key,
    ];
    final after = [...rows]..removeAt(from)..insert(to, rows[from]);
    // Past a gap or a way between stops only: nothing moved.
    if (_same(layout(rows), layout(after))) return;

    // Above the first part's name still means that part.
    var part = DayPart.morning;
    var index = 0;
    for (final r in after) {
      if (r is _ItemRow && r.item.id == item.id) break;
      if (r is _PartRow) {
        part = r.part;
        index = 0;
      } else if (r is _ItemRow) {
        index++;
      }
    }
    final before = data.itemsOn(day);
    final list = dropStop(before, item, part, index);
    final start = list.firstWhere((i) => i.id == item.id).startTime;
    final l10n = AppLocalizations.of(context);
    _saveMoves(before, list, start == item.startTime ? l10n.stopOrdered : l10n.stopMovedTo(data.itemTitle(item), start!));
  }

  static bool _same(List<String> a, List<String> b) =>
      a.length == b.length && a.indexed.every((e) => e.$2 == b[e.$1]);

  Future<void> _editStop(TripData data, ItineraryItem item, DayPart part) async {
    final edit = await showStopSheet(context, data: data, item: item, part: part);
    if (edit == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final title = data.itemTitle(item);
    switch (edit) {
      case RemoveStop():
        await _removeStop(item, item.placeId == null ? l10n.stopRemoved(title) : l10n.stopRemovedInPool(title));
      case ChangeStop(item: final changed, part: final to):
        final away = !sameDay(changed.day, item.day);
        final before = data.itemsOn(changed.day);
        final list = placeStop(before, changed, to);
        final n = data.trip.days.indexWhere((d) => sameDay(d, changed.day)) + 1;
        _saveMoves([...before, if (away) item], list, away ? l10n.stopMovedDay(title, n) : l10n.stopSaved(title));
    }
  }

  /// Shows [after] at once and saves what differs from [before], with undo.
  void _saveMoves(List<ItineraryItem> before, List<ItineraryItem> after, String said) {
    final changes = changesBetween(before, after);
    if (changes.isEmpty) return;
    final old = {for (final i in before) i.id: i};
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final changed = {for (final c in changes) c.id};
    // Undo may come after this screen is gone, so nothing in it needs the context.
    final container = ProviderScope.containerOf(context, listen: false);
    Future<bool> write(List<StopChange> changes, List<ItineraryItem> shown) =>
        _write(changes, shown, container: container, messenger: messenger, failed: l10n.homeSaveFailed);
    final saved = write(changes, [for (final i in after) if (changed.contains(i.id)) i]);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          // Above the add button, which stays in reach.
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 84),
          persist: false,
          duration: undoWindow,
          content: Text(said),
          action: SnackBarAction(
            label: l10n.undo,
            textColor: Sunset.sun,
            onPressed: () async {
              if (!await saved) return;
              await write([for (final c in changes) (id: c.id, to: c.from, from: c.to)], [for (final id in changed) old[id]!]);
            },
          ),
        ),
      );
  }

  /// Saves [changes], showing the stops as [shown] until the trip has them. False when it failed;
  /// the stops are then back where they were.
  Future<bool> _write(
    List<StopChange> changes,
    List<ItineraryItem> shown, {
    required ProviderContainer container,
    required ScaffoldMessengerState messenger,
    required String failed,
  }) {
    final actions = container.read(tripActionsProvider);
    final done = Completer<bool>();
    if (mounted) setState(() => _moved.addAll({for (final i in shown) i.id: i}));
    _saves = _saves.then((_) async {
      var ok = true;
      try {
        await actions.retimeStops(changes);
      } catch (_) {
        ok = false;
        if (messenger.mounted) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(failed)));
        }
      }
      done.complete(ok);
      try {
        container.invalidate(tripDataProvider(widget.tripId));
        if (mounted) await container.read(tripDataProvider(widget.tripId).future);
      } catch (_) {} // The screen shows its own error.
      if (!mounted) return;
      // A later move of the same stop is still on its way.
      setState(() => _moved.removeWhere((id, item) => shown.any((s) => identical(s, item))));
    });
    return done.future;
  }

  /// Takes a stop off the day: gone at once, and for real when the undo bar goes away.
  Future<void> _removeStop(ItineraryItem item, String said) async {
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final hidden = ref.read(hiddenStopsProvider.notifier);
    final actions = ref.read(tripActionsProvider);
    final tripId = widget.tripId;
    hidden.hide(item.id);
    messenger.hideCurrentSnackBar();
    final reason = await messenger
        .showSnackBar(
          SnackBar(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 84),
            persist: false,
            duration: undoWindow,
            content: Text(said),
            action: SnackBarAction(label: l10n.undo, textColor: Sunset.sun, onPressed: () {}),
          ),
        )
        .closed;
    if (reason == SnackBarClosedReason.action) return hidden.show(item.id);
    try {
      await actions.removeStops([item.id]);
      container.invalidate(tripDataProvider(tripId));
      // Stays hidden: until the trip has reloaded it would show again.
    } catch (_) {
      hidden.show(item.id);
      if (messenger.mounted) messenger.showSnackBar(SnackBar(content: Text(l10n.homeSaveFailed)));
    }
  }

  _StopState _stateOf(ItineraryItem item, ItineraryItem? next, bool isToday) => switch (item) {
    _ when !isToday => _StopState.upcoming,
    _ when item == next => _StopState.next,
    _ when _isPast(item) => _StopState.done,
    _ => _StopState.upcoming,
  };

  /// The free time before stop [i]; on today's date, what is left of it.
  DayGap? _gapBefore(List<ItineraryItem> items, int i, {required bool isToday}) {
    final gap = i == 0 ? null : gapBetween(items[i - 1], items[i]);
    return isToday ? gap?.from(_now.hour * 60 + _now.minute) : gap;
  }

  String _subtitle(TripData data, ItineraryItem item) {
    final category = data.place(item.placeId)?.category.label(context.l10n);
    return [
      ?item.startTime,
      ?(category ?? _kindLabel(item.kind)),
      if (item.durationMinutes case final m?) formatDuration(context.l10n, m),
    ].join(' · ');
  }

  String? _kindLabel(String kind) => switch (kind) {
    'flight' => context.l10n.kindFlight,
    'lodging' => context.l10n.kindLodging,
    'transport' => context.l10n.kindTransport,
    'note' => context.l10n.kindNote,
    _ => null,
  };

  DateTime? _startOf(ItineraryItem item) {
    final t = item.startTime;
    if (t == null) return null;
    final parts = t.split(':');
    return DateTime(_now.year, _now.month, _now.day, int.parse(parts[0]), int.parse(parts[1]));
  }

  bool _isPast(ItineraryItem item) {
    final start = _startOf(item);
    if (start == null) return false;
    return start.add(Duration(minutes: item.durationMinutes ?? 60)).isBefore(_now);
  }

  /// The first timed stop today that hasn't started yet.
  ItineraryItem? _nextUp(List<ItineraryItem> items) {
    for (final item in items) {
      final start = _startOf(item);
      if (start != null && start.isAfter(_now)) return item;
    }
    return null;
  }
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({required this.days, required this.selected, required this.onSelect, this.weather});

  final List<DateTime> days;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  /// Adds each day's icon and high under its date.
  final TripWeather? weather;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: weather == null ? 68 : weatherStripHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final d = days[i];
          final on = sameDay(d, selected);
          final w = weather?.day(d);
          return Semantics(
            selected: on,
            button: true,
            label: DateFormat('d.M').format(d),
            child: Material(
              color: on ? Sunset.coral : Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onSelect(d),
                child: SizedBox(
                  width: 60,
                  // Shrinks to fit when the phone's text is set large.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(shortWeekday(context.l10n, d), style: TextStyle(fontSize: 13, color: on ? Colors.white : Sunset.muted)),
                      Text('${d.day}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: on ? Colors.white : Sunset.ink)),
                      if (w != null) ...[
                        SkyIcon(w.sky, size: 20, cloud: on ? const Color(0xFFFFD9E0) : const Color(0xFFA99FC4)),
                        Text(degrees(w.max), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: on ? Colors.white : Sunset.ink)),
                      ],
                    ],
                  ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NextUpCard extends StatelessWidget {
  const _NextUpCard({required this.title, required this.item, required this.now});

  final String title;
  final ItineraryItem item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final parts = item.startTime!.split(':');
    final start = DateTime(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));
    final minutes = start.difference(now).inMinutes;
    final until = minutes < 60 ? context.l10n.todayIn(minutes) : context.l10n.todayInHours(minutes ~/ 60, minutes % 60);
    final details = [item.startTime, if (item.durationMinutes != null) formatDuration(context.l10n, item.durationMinutes!)].join(' · ');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Sunset.violet, borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(context.l10n.todayNext, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Sunset.sun, borderRadius: BorderRadius.circular(99)),
                child: Text(until, style: const TextStyle(color: Sunset.ink, fontWeight: FontWeight.w800, fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(details, style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 15)),
        ],
      ),
    );
  }
}

/// 45 → "45 דק׳", 90 → "שעה וחצי", 120 → "שעתיים", 150 → "2.5 ש׳".
String formatDuration(AppLocalizations l10n, int minutes) => switch (minutes) {
      60 => l10n.durHour,
      90 => l10n.durHourHalf,
      120 => l10n.durTwoHours,
      < 60 => l10n.durMinutes(minutes),
      _ when minutes % 60 == 0 => l10n.durHours('${minutes ~/ 60}'),
      _ => l10n.durHours((minutes / 60).toStringAsFixed(1)),
    };

/// A line of the day's list. Only [_ItemRow]s can be dragged.
sealed class _Row {
  const _Row();

  String get key;
}

class _PartRow extends _Row {
  const _PartRow(this.part);

  final DayPart part;

  @override
  String get key => 'part-${part.name}';
}

class _EmptyRow extends _Row {
  const _EmptyRow(this.part);

  final DayPart part;

  @override
  String get key => 'empty-${part.name}';
}

class _GapRow extends _Row {
  const _GapRow(this.gap);

  final DayGap gap;

  @override
  String get key => 'gap-${gap.after.id}';
}

class _LegRow extends _Row {
  const _LegRow(this.mode, this.to);

  final TravelMode mode;
  final ItineraryItem to;

  @override
  String get key => 'leg-${to.id}';
}

class _ItemRow extends _Row {
  const _ItemRow(this.item, this.part, {required this.close});

  final ItineraryItem item;
  final DayPart part;

  /// Right under the way here, which has its own space.
  final bool close;

  @override
  String get key => 'item-${item.id}';
}

class _PartHeader extends StatelessWidget {
  const _PartHeader({required this.part});

  final DayPart part;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Semantics(
        header: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(partName(l10n, part), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(width: 8),
            Text(partHours(l10n, part), style: const TextStyle(fontSize: 13, color: Sunset.muted)),
          ],
        ),
      ),
    );
  }
}

/// A part of the day with nothing in it: drop a stop on it, or tap it to add one.
class _EmptyPart extends StatelessWidget {
  const _EmptyPart({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFC9BDD0), width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Center(
            child: Text(
              AppLocalizations.of(context).partEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, color: Sunset.muted),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A stop's card while it is dragged: a little larger, outlined and off the page.
class _Lifted extends StatelessWidget {
  const _Lifted({required this.animation, required this.top, required this.child});

  final Animation<double> animation;

  /// The space above the card, which isn't part of it.
  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(Sunset.radius);
    Widget over(BoxDecoration d) => Positioned.fill(
      top: top,
      child: IgnorePointer(child: DecoratedBox(decoration: d)),
    );
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (_, child) {
        final t = Curves.easeOut.transform(animation.value);
        return Transform.scale(
          scale: 1 + 0.03 * t,
          child: Stack(
            children: [
              over(
                BoxDecoration(
                  borderRadius: radius,
                  boxShadow: [BoxShadow(color: Sunset.ink.withValues(alpha: 0.28 * t), blurRadius: 28, offset: const Offset(0, 14))],
                ),
              ),
              child!,
              over(
                BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: Sunset.coralInk.withValues(alpha: t), width: 2),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The dots that drag a stop right away; holding the rest of the card does it too.
class _DragHandle extends StatelessWidget {
  const _DragHandle({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: Semantics(
      label: AppLocalizations.of(context).stopDrag,
      child: const SizedBox(width: 44, height: 48, child: Icon(Icons.drag_indicator_rounded, color: Sunset.muted)),
    ),
  );
}

enum _StopState { done, next, upcoming }

class _StopTile extends StatelessWidget {
  const _StopTile({required this.number, required this.title, required this.subtitle, required this.state, required this.onTap, required this.handle, this.weather});

  final int number;
  final String title;
  final String subtitle;
  final _StopState state;
  final VoidCallback onTap;
  final Widget handle;
  final StopWeather? weather;

  @override
  Widget build(BuildContext context) {
    final done = state == _StopState.done;
    final (badgeBg, badgeFg) = switch (state) {
      _StopState.done => (Sunset.mintTint, Sunset.mint),
      _StopState.next => (Sunset.violetTint, Sunset.violet),
      _StopState.upcoming => (Sunset.coralTint, Sunset.coralInk),
    };
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Sunset.radius),
      side: state == _StopState.next ? const BorderSide(color: Sunset.violet, width: 2) : BorderSide.none,
    );
    return Material(
      color: Colors.white,
      shape: shape,
      child: InkWell(
      customBorder: shape,
      onTap: onTap,
      child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 2, 10),
      child: _WithWeather(
        weather: weather,
        child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(14)),
            child: done
                ? Icon(Icons.check_rounded, color: badgeFg, semanticLabel: context.l10n.todayDone)
                : Text('$number', style: TextStyle(color: badgeFg, fontWeight: FontWeight.w800, fontSize: 16)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: done ? Sunset.muted : Sunset.ink,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (subtitle.isNotEmpty) Text(subtitle, style: const TextStyle(fontSize: 13, color: Sunset.muted)),
              ],
            ),
          ),
          if (weather case final w?) StopTemp(w),
          handle,
        ],
      ),
      ),
      ),
      ),
    );
  }
}

/// A free-text note between the stops: yellow, with its hours and details. Tapping it edits it.
class _NoteTile extends StatelessWidget {
  const _NoteTile({required this.note, required this.state, required this.onTap, required this.handle, this.weather});

  final ItineraryItem note;
  final _StopState state;
  final VoidCallback onTap;
  final Widget handle;
  final StopWeather? weather;

  @override
  Widget build(BuildContext context) {
    final done = state == _StopState.done;
    final minutes = note.durationMinutes;
    final when = [
      ?noteHours(note),
      if (note.startTime != null && minutes != null) formatDuration(context.l10n, minutes),
    ].join(' · ');
    return Material(
      color: Sunset.sunTint,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sunset.radius),
        side: state == _StopState.next ? const BorderSide(color: Sunset.violet, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Sunset.radius)),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 2, 10),
          child: _WithWeather(
            weather: weather,
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: done ? Sunset.mintTint : Sunset.sun, borderRadius: BorderRadius.circular(14)),
                child: done
                    ? Icon(Icons.check_rounded, color: Sunset.mint, semanticLabel: context.l10n.todayDone)
                    : Icon(Icons.sticky_note_2_rounded, color: Sunset.ink, size: 22, semanticLabel: context.l10n.kindNote),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.title ?? '',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: done ? Sunset.muted : Sunset.ink,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (when.isNotEmpty) Text(when, style: const TextStyle(fontSize: 13, color: Sunset.muted)),
                      if (note.notes case final d?)
                        Padding(padding: const EdgeInsets.only(top: 6), child: Text(d, style: const TextStyle(fontSize: 14))),
                    ],
                  ),
                ),
              ),
              if (weather case final w?) SizedBox(height: 40, child: StopTemp(w)),
              handle,
            ],
          ),
          ),
        ),
      ),
    );
  }
}

/// A stop's row, with a line under it when rain or snow is likely while we are there.
class _WithWeather extends StatelessWidget {
  const _WithWeather({required this.weather, required this.child});

  final StopWeather? weather;
  final Widget child;

  @override
  Widget build(BuildContext context) => weather?.wet == null
      ? child
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [child, const SizedBox(height: 10), WetLine(weather)],
        );
}

/// One of the two cities on a day that moves on.
class _CityWeather extends StatelessWidget {
  const _CityWeather({required this.name, required this.day, required this.morning, required this.onTap});

  final String name;
  final DayWeather day;
  final bool morning;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(Sunset.radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(morning ? l10n.wxMorning : l10n.wxNoon, style: const TextStyle(fontSize: 13, color: Sunset.muted)),
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Row(
                children: [
                  SkyIcon(day.sky, size: 30, label: false),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${degrees(day.max)} / ${degrees(day.min)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        Text(skyWords(l10n, day.sky), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Free time between two stops, and a way to fill it.
class _GapButton extends StatelessWidget {
  const _GapButton({required this.gap, required this.onTap});

  final DayGap gap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Material(
          color: Sunset.coralTint,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Row(
                  children: [
                    const Icon(Icons.add_rounded, color: Sunset.coralInk, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.l10n.todayFree(clock(gap.start), clock(gap.end)),
                        style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(context.l10n.todayAddHere, style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _Leg extends StatelessWidget {
  const _Leg({required this.mode});

  final TravelMode mode;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(32, 8, 0, 8),
        child: Row(
          children: [
            Container(width: 2, height: 20, color: Sunset.line),
            const SizedBox(width: 8),
            Text(mode.label(context.l10n), style: const TextStyle(fontSize: 13, color: Sunset.muted)),
          ],
        ),
      );
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Sunset.radius)),
        child: Text(
          context.l10n.todayEmpty,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Sunset.muted, fontSize: 16),
        ),
      );
}

/// The trip's name as a pill at the top of לו״ז. Tapping it brings up the trip switcher.
class TripNameButton extends StatelessWidget {
  const TripNameButton({super.key, required this.trip, required this.onTap, this.onPhoto = false});

  final Trip trip;
  final VoidCallback onTap;

  /// Frosted white on the header photo instead of a white pill.
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final flag = trip.countryCodes.isEmpty ? '' : tripFlags(trip).split(' ').first;
    return Semantics(
      button: true,
      hint: context.l10n.moreSwitchTrip,
      child: Material(
        color: onPhoto ? const Color(0x38FFFFFF) : Colors.white,
        elevation: onPhoto ? 0 : 2,
        shadowColor: const Color(0x331B1036),
        shape: onPhoto ? const StadiumBorder(side: BorderSide(color: Color(0x73FFFFFF))) : const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 10, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (flag.isNotEmpty) ...[Text(flag, style: const TextStyle(fontSize: 16)), const SizedBox(width: 8)],
                  Flexible(
                    child: Text(
                      trip.name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: onPhoto ? Colors.white : null),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.keyboard_arrow_down_rounded, size: 22, color: onPhoto ? Colors.white : null),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
