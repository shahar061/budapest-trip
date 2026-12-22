import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../data/weather.dart';
import '../home/trip_day.dart';
import '../theme.dart';
import '../widgets/category.dart';
import 'weather_look.dart';

/// A day hour by hour, with its stops alongside.
Future<void> showWeatherSheet(BuildContext context, {required String tripId, required DateTime day}) => showModalBottomSheet<void>(
  context: context,
  // Over the bottom bar, not under it.
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: Colors.white,
  builder: (_) => WeatherSheet(tripId: tripId, day: day),
);

class WeatherSheet extends ConsumerWidget {
  const WeatherSheet({super.key, required this.tripId, required this.day});

  final String tripId;
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(tripDataProvider(tripId)).value;
    final trip = ref.watch(tripWeatherProvider(tripId));
    final cities = trip.on(day);
    if (data == null || cities.isEmpty) return const SizedBox(height: 200);
    final main = cities.last.weather;
    final weekday = DateFormat.EEEE(Localizations.localeOf(context).languageCode).format(day);
    final fetched = trip.fetchedFor(day);
    const small = TextStyle(fontSize: 12, color: Sunset.muted);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SkyIcon(main.sky, size: 44, label: false),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.wxDayNight(degrees(main.max), degrees(main.min)), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    Text(spellWords(l10n, main) ?? skyWords(l10n, main.sky), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    Text(
                      [cities.map((c) => c.city.name).join(', '), weekday, DateFormat('d.M').format(day)].join(' · '),
                      style: const TextStyle(fontSize: 14, color: Sunset.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (cities.every((c) => c.weather.hours.isEmpty))
            Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(l10n.wxNoHours, style: const TextStyle(color: Sunset.muted)))
          else
            _Hours(data: data, day: day, cities: cities),
          const SizedBox(height: 12),
          Wrap(
            spacing: 18,
            children: [
              if (main.sunset case final t?) Text(l10n.wxSunset(t), style: const TextStyle(fontSize: 14)),
              if (main.wind case final w?) Text(l10n.wxWind(w), style: const TextStyle(fontSize: 14)),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              if (fetched != null)
                Text(l10n.wxUpdated(DateFormat(sameDay(fetched, DateTime.now()) ? 'HH:mm' : 'd.M HH:mm').format(fetched)), style: small),
              const WeatherCredit(),
            ],
          ),
        ],
      ),
    );
  }
}

class _Hours extends StatelessWidget {
  const _Hours({required this.data, required this.day, required this.cities});

  final TripData data;
  final DateTime day;
  final List<({TripCity city, DayWeather weather})> cities;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Just before midnight nothing has started, so the whole day's timed stops are ahead.
    final stops = [for (final s in planDay(data, day, day.subtract(const Duration(minutes: 1))).queue) if (s.start != null) s];
    double hourOf(DateTime t) => t.difference(day).inMinutes / 60;
    final first = stops.fold(8, (m, s) => math.min(m, s.start!.hour));
    final last = stops.fold(22, (m, s) => math.max(m, math.min(23, hourOf(s.end!).ceil() - 1)));
    // On a day that moves on, the next city from noon.
    final hours = [for (var h = first; h <= last; h++) (h < 12 ? cities.first : cities.last).weather.at(h)];
    final row = 36 * MediaQuery.textScalerOf(context).scale(14) / 14;

    // Stops that overlap stand side by side. A short one still takes the height of its name.
    final lanes = <double>[];
    final blocks = <({DayStop stop, int lane, double top, double height})>[];
    for (final s in stops) {
      final start = hourOf(s.start!);
      final end = math.max(start + 0.9, math.min(hourOf(s.end!), last + 1.0));
      var lane = lanes.indexWhere((until) => until <= start);
      if (lane < 0) {
        lane = lanes.length;
        lanes.add(end);
      } else {
        lanes[lane] = end;
      }
      blocks.add((stop: s, lane: lane, top: (start - first) * row, height: (end - start) * row));
    }
    const head = TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Sunset.muted);

    return LayoutBuilder(
      builder: (context, box) {
        final half = box.maxWidth * 0.44;
        final width = lanes.isEmpty ? half : half / lanes.length;
        return Column(
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.wxTitle, style: head)),
                if (stops.isNotEmpty) SizedBox(width: half, child: Text(l10n.wxPlanned, style: head)),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: math.max(hours.length * row, blocks.fold(0, (m, b) => math.max(m, b.top + b.height))),
              child: Stack(
                children: [
                  for (final (i, h) in hours.indexed)
                    if (h != null) Positioned(top: i * row, left: 0, right: 0, height: row, child: _HourRow(h)),
                  for (final b in blocks)
                    PositionedDirectional(
                      end: (lanes.length - 1 - b.lane) * width,
                      width: width,
                      top: b.top,
                      height: b.height,
                      child: _StopBlock(data: data, item: b.stop.item),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HourRow extends StatelessWidget {
  const _HourRow(this.hour);

  final HourWeather hour;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: hour.wet ? Sunset.skyTint : null,
      border: const Border(top: BorderSide(color: Color(0xFFF6E5DE))),
    ),
    child: Row(
      children: [
        SizedBox(width: 48, child: Text(hourLabel(hour.hour), maxLines: 1, softWrap: false, style: TextStyle(fontSize: 14, color: hour.wet ? Sunset.skyInk : Sunset.muted))),
        SkyIcon(hour.wet ? hour.wetSky : hour.sky, night: hour.night, size: 22, cloud: hour.wet ? Sunset.skyCloud : const Color(0xFFA99FC4)),
        const SizedBox(width: 8),
        SizedBox(width: 34, child: Text(degrees(hour.temp), maxLines: 1, softWrap: false, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
        if (hour.chance >= 30)
          Text('${hour.chance}%', maxLines: 1, softWrap: false, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Sunset.skyInk)),
      ],
    ),
  );
}

class _StopBlock extends StatelessWidget {
  const _StopBlock({required this.data, required this.item});

  final TripData data;
  final ItineraryItem item;

  @override
  Widget build(BuildContext context) {
    final place = data.place(item.placeId);
    final look = place == null ? null : categoryLook(place.category);
    final (bg, fg) = look != null
        ? (look.bg, look.fg)
        : item.kind == 'note'
        ? (Sunset.sunTint, Sunset.ink)
        : (Sunset.violetTint, Sunset.violet);
    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(4, 2, 0, 2),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(
        data.itemTitle(item),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 13, height: 1.2, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}
