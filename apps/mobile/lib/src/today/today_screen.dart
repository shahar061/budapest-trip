import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../add/add_to_day_sheet.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../data/weather.dart';
import '../home/trip_day.dart' show planDay;
import '../theme.dart';
import '../timeline/note_sheet.dart';
import '../timeline/timeline_screen.dart' show clock;
import '../trips/trips_screen.dart';
import '../weather/weather_look.dart';
import '../weather/weather_sheet.dart';
import '../widgets/add_button.dart';
import '../widgets/async_view.dart';
import 'trip_hero.dart';

const _weekdays = ['ב׳', 'ג׳', 'ד׳', 'ה׳', 'ו׳', 'ש׳', 'א׳']; // DateTime.weekday 1 = Monday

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
        builder: (data) {
          final days = data.trip.days;
          final day = _selected ?? _defaultDay(data.trip);
          final index = days.indexWhere((d) => sameDay(d, day));
          final items = data.itemsOn(day);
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
            label: 'הוספה ליום ${index + 1}',
            onPressed: () => showAddToDaySheet(context, tripId: widget.tripId, day: day),
            child: RefreshIndicator(
            onRefresh: () {
              ref.invalidate(cityForecastProvider);
              return ref.refresh(tripDataProvider(widget.tripId).future);
            },
            child: ListView(
              padding: const EdgeInsets.only(bottom: WithAddButton.clearance),
              children: [
                TripHero(
                  trip: data.trip,
                  title: 'יום ${index + 1}${data.trip.destination == null ? '' : ' ב${data.trip.destination}'}',
                  subtitle: 'יום ${_weekdays[day.weekday - 1]} · ${DateFormat('d.M').format(day)}',
                  now: _now,
                  strip: _DayStrip(days: days, selected: day, onSelect: (d) => setState(() => _selected = d), weather: anyForecast ? weather : null),
                  stripHeight: anyForecast ? weatherStripHeight : 68,
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      if (next != null) ...[
                        _NextUpCard(title: data.itemTitle(next), item: next, now: _now),
                        const SizedBox(height: 16),
                      ],
                      if (items.isEmpty)
                        const _EmptyDay()
                      else
                        for (final (i, item) in items.indexed) ...[
                          if (_gapBefore(items, i, isToday: isToday) case final gap?)
                            _GapButton(gap: gap, onTap: () => showAddToDaySheet(context, tripId: widget.tripId, day: day, gap: gap)),
                          if (i > 0 && item.travelMode != null) _Leg(mode: item.travelMode!),
                          if (i > 0 && item.travelMode == null) const SizedBox(height: 10),
                          if (item.kind == 'note')
                            _NoteTile(
                              note: item,
                              state: _stateOf(item, next, isToday),
                              weather: weatherAt(item),
                              onTap: () => showNoteSheet(context, widget.tripId, day: item.day, note: item),
                            )
                          else
                            _StopTile(
                              // Notes sit between the stops and aren't counted.
                              number: items.take(i + 1).where((x) => x.kind != 'note').length,
                              title: data.itemTitle(item),
                              subtitle: _subtitle(data, item),
                              state: _stateOf(item, next, isToday),
                              weather: weatherAt(item),
                            ),
                        ],
                    ],
                  ),
                ),
              ],
            ),
            ),
          );
        },
      ),
    );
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
    final category = data.place(item.placeId)?.category.label;
    return [item.startTime, category ?? _kindLabel(item.kind)].whereType<String>().join(' · ');
  }

  static String? _kindLabel(String kind) => const {'flight': 'טיסה', 'lodging': 'לינה', 'transport': 'נסיעה', 'note': 'הערה'}[kind];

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
                      Text(_weekdays[d.weekday - 1], style: TextStyle(fontSize: 13, color: on ? Colors.white : Sunset.muted)),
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
    final until = minutes < 60 ? 'בעוד $minutes דק׳' : 'בעוד ${(minutes / 60).floor()} ש׳ ${minutes % 60} דק׳';
    final details = [item.startTime, if (item.durationMinutes != null) formatDuration(item.durationMinutes!)].join(' · ');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Sunset.violet, borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('הבא בתור', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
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
String formatDuration(int minutes) => switch (minutes) {
      60 => 'שעה',
      90 => 'שעה וחצי',
      120 => 'שעתיים',
      < 60 => '$minutes דק׳',
      _ when minutes % 60 == 0 => '${minutes ~/ 60} ש׳',
      _ => '${(minutes / 60).toStringAsFixed(1)} ש׳',
    };

enum _StopState { done, next, upcoming }

class _StopTile extends StatelessWidget {
  const _StopTile({required this.number, required this.title, required this.subtitle, required this.state, this.weather});

  final int number;
  final String title;
  final String subtitle;
  final _StopState state;
  final StopWeather? weather;

  @override
  Widget build(BuildContext context) {
    final done = state == _StopState.done;
    final (badgeBg, badgeFg) = switch (state) {
      _StopState.done => (Sunset.mintTint, Sunset.mint),
      _StopState.next => (Sunset.violetTint, Sunset.violet),
      _StopState.upcoming => (Sunset.coralTint, Sunset.coralInk),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sunset.radius),
        border: state == _StopState.next ? Border.all(color: Sunset.violet, width: 2) : null,
      ),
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
                ? Icon(Icons.check_rounded, color: badgeFg, semanticLabel: 'הושלם')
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
        ],
      ),
      ),
    );
  }
}

/// A free-text note between the stops: yellow, with its hours and details. Tapping it edits it.
class _NoteTile extends StatelessWidget {
  const _NoteTile({required this.note, required this.state, required this.onTap, this.weather});

  final ItineraryItem note;
  final _StopState state;
  final VoidCallback onTap;
  final StopWeather? weather;

  @override
  Widget build(BuildContext context) {
    final done = state == _StopState.done;
    final minutes = note.durationMinutes;
    final when = [
      ?noteHours(note),
      if (note.startTime != null && minutes != null) formatDuration(minutes),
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                    ? const Icon(Icons.check_rounded, color: Sunset.mint, semanticLabel: 'הושלם')
                    : const Icon(Icons.sticky_note_2_rounded, color: Sunset.ink, size: 22, semanticLabel: 'הערה'),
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
                        'פנוי ${clock(gap.start)} עד ${clock(gap.end)}',
                        style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const Text('הוספה כאן', style: TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w700)),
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
            Text(mode.label, style: const TextStyle(fontSize: 13, color: Sunset.muted)),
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
        child: const Text(
          'היום הזה עוד ריק. הוסיפו מקומות מהמאגר.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Sunset.muted, fontSize: 16),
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
      hint: 'החלפת טיול',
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
