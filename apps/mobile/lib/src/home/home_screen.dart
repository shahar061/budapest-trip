import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../checklist/checklist_screen.dart' show memberName, ownerOf;
import '../data/checklist.dart';
import '../data/documents.dart';
import '../data/expenses.dart';
import '../data/legs.dart';
import '../data/maps_link.dart';
import '../data/models.dart';
import '../data/money.dart';
import '../data/providers.dart';
import '../data/stays.dart';
import '../data/weather.dart';
import '../documents/documents_screen.dart' show openDocument;
import '../expenses/expenses_screen.dart' show Ledger;
import '../l10n.dart';
import '../place/place_sheet.dart';
import '../stays/stays_screen.dart' show cityName, stayMapsUri;
import '../theme.dart';
import '../timeline/note_sheet.dart';
import '../timeline/timeline_screen.dart' show legBetween, straightMeters;
import '../today/trip_hero.dart';
import '../travelers/traveler_faces.dart';
import '../trips/trips_screen.dart' show countdown, openNewTrip, tripDates;
import '../widgets/async_view.dart';
import '../weather/weather_look.dart';
import '../weather/weather_sheet.dart';
import '../widgets/onward_chevron.dart';
import 'done_stops.dart';
import 'home_cards.dart';
import 'late_sheet.dart';
import 'trip_day.dart';

/// הטיול: the trip's home. Before the trip, the countdown and what is still missing; on a trip day,
/// what is on now and what comes next; after it, the recap. It moves between the three by itself.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, required this.tripId, this.now});

  final String tripId;

  /// Fixed in tests; the clock otherwise.
  final DateTime? now;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _tick;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    if (widget.now != null) return;
    // "20 minutes left" has to stay true while the screen is open.
    _tick = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _tick?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final id = widget.tripId;
    ref.invalidate(staysProvider(id));
    ref.invalidate(documentsProvider(id));
    ref.invalidate(expensesProvider(id));
    ref.invalidate(membersProvider(id));
    ref.invalidate(checklistProvider(id));
    ref.invalidate(legProvider);
    ref.invalidate(cityForecastProvider);
    ref.invalidate(tripDataProvider(id));
    await ref.read(tripDataProvider(id).future);
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.tripId;
    final data = ref.watch(tripDataProvider(id));
    return Scaffold(
      body: AsyncView(
        value: data,
        onRetry: () => ref.invalidate(tripDataProvider(id)),
        builder: (data) {
          final now = widget.now ?? DateTime.now();
          final moment = tripMoment(data, now);
          return RefreshIndicator(
            onRefresh: _refresh,
            child: switch (moment.phase) {
              TripPhase.before => _Before(data: data, now: now),
              TripPhase.during => _During(data: data, day: moment.day, now: now),
              TripPhase.after => _After(data: data, now: now),
            },
          );
        },
      ),
    );
  }
}

/// The photo with the title, the cards climbing over its foot, and the travelers and the photo's
/// credit under them.
class _Page extends StatelessWidget {
  const _Page({required this.trip, required this.title, required this.subtitle, required this.cards, this.trailing});

  final Trip trip;
  final String title;
  final String subtitle;

  /// Across from the subtitle, on the photo.
  final Widget? trailing;
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeHero(trip: trip, title: title, subtitle: subtitle, trailing: trailing),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 130),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final c in cards) ...[c, const SizedBox(height: 12)],
              TravelersRow(tripId: trip.id),
              const SizedBox(height: 4),
              CoverFooter(tripId: trip.id),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Where the trip goes and when, under the title before and after it.
String _whereAndWhen(Trip trip) =>
    '${trip.stops.length > 1 ? trip.stops.join(' · ') : trip.destination ?? trip.name} · \u2066${tripDates(trip)}\u2069';

String _date(DateTime d) => DateFormat('d.M').format(d);
String _clock(DateTime t) => DateFormat('HH:mm').format(t);
String _weekday(BuildContext context, DateTime d) => DateFormat.EEEE(Localizations.localeOf(context).languageCode).format(d);

/// "20 דק׳", "1:40 שע׳".
String _span(AppLocalizations l10n, Duration d) {
  // Rounded up, so "1 minute left" never reads as zero.
  final minutes = (d.inSeconds / 60).ceil();
  if (minutes < 60) return l10n.homeMinutes(minutes);
  return l10n.homeHours('${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}');
}

void _open(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);

// ---------------------------------------------------------------------------
// Before

class _Before extends ConsumerWidget {
  const _Before({required this.data, required this.now});

  final TripData data;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trip = data.trip;
    final base = '/t/${trip.id}';
    final list = ref.watch(checklistProvider(trip.id)).value;
    final stays = ref.watch(staysProvider(trip.id)).value;
    final docs = ref.watch(documentsProvider(trip.id)).value;

    final uncovered = stays == null ? const <NightCover>[] : [for (final n in nightCoverage(trip, stays)) if (n.stays.isEmpty) n];
    final empty = [for (final d in trip.days) if (data.itemsOn(d).isEmpty) d];
    final waiting = _unplanned(data, ref).length;
    final days = trip.days.length;

    return _Page(
      trip: trip,
      title: countdown(l10n, trip, now),
      subtitle: _whereAndWhen(trip),
      cards: [
        if (list != null) _ChecklistCard(trip: trip, list: list),
        if (ref.watch(tripWeatherProvider(trip.id)) case final weather when trip.days.any((d) => weather.day(d) != null))
          _ForecastCard(trip: trip, weather: weather, now: now),
        if (uncovered.isNotEmpty || empty.isNotEmpty)
          PlainCard(
            title: l10n.homeMissing,
            children: [
              if (uncovered.isNotEmpty)
                InfoRow(
                  badge: const IconBadge(Icons.hotel_rounded, bg: Sunset.coralTint, fg: Sunset.coralInk),
                  title: l10n.homeNoBed(uncovered.length),
                  subtitle: _dates([for (final n in uncovered) n.night]),
                  trailing: CardLink(l10n.homeAdd, onTap: () => context.push('$base/stays')),
                ),
              if (empty.isNotEmpty)
                InfoRow(
                  badge: const IconBadge(Icons.calendar_month_rounded),
                  title: l10n.homeEmptyDays(empty.length),
                  subtitle: waiting > 0 ? l10n.homeFreeDayHint(waiting) : _dates(empty),
                  trailing: CardLink(l10n.homePlan, onTap: () => context.go('$base/today')),
                ),
            ],
          ),
        _Tiles(
          HomeTile(
            icon: Icons.calendar_month_rounded,
            label: l10n.homePlannedDays,
            value: l10n.homeOf(days - empty.length, days),
            hint: l10n.homeToPlan,
            onTap: () => context.go('$base/today'),
          ),
          HomeTile(
            icon: Icons.description_rounded,
            label: l10n.homeDocs,
            value: docs == null ? '…' : l10n.homeDocsSaved(docs.length),
            hint: docs == null ? '' : l10n.homeOffline(docs.where((d) => d.availableOffline).length),
            onTap: () => context.push('$base/documents'),
          ),
        ),
      ],
    );
  }

  /// "14.3, 15.3, 16.3" and an ellipsis past four.
  static String _dates(List<DateTime> days) => [...days.take(4).map(_date), if (days.length > 4) '…'].join(', ');
}

/// The trip's days as far as the forecast reaches, and when the next one arrives.
class _ForecastCard extends StatelessWidget {
  const _ForecastCard({required this.trip, required this.weather, required this.now});

  final Trip trip;
  final TripWeather weather;
  final DateTime now;

  /// More than these are in לו״ז.
  static const _shown = 7;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final known = [for (final d in trip.days) if (weather.on(d) case final all when all.isNotEmpty) (day: d, all: all)];
    final missing = [for (final d in trip.days) if (daysBetween(now, d) > forecastReach) d];
    const muted = TextStyle(fontSize: 14, color: Sunset.muted);
    const line = BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFF6E5DE))));
    String short(DateTime d) => '${shortWeekday(l10n, d)} ${_date(d)}';

    Widget row(DateTime day, List<Widget> rest, {VoidCallback? onTap, bool onwards = false}) => InkWell(
      onTap: onTap,
      child: Container(
        decoration: line,
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 66),
              child: Text(onwards ? l10n.wxOnwards(short(day)) : short(day), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 12),
            ...rest,
          ],
        ),
      ),
    );

    return PlainCard(
      title: l10n.wxForecast,
      children: [
        for (final d in known.take(_shown))
          row(
            d.day,
            [
              SkyIcon(d.all.last.weather.sky, label: false),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  [if (trip.cities.length > 1) d.all.last.city.name, skyWords(l10n, d.all.last.weather.sky)].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
              ),
              const SizedBox(width: 8),
              Text(degrees(d.all.last.weather.max), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 38),
                child: Text(degrees(d.all.last.weather.min), textAlign: TextAlign.end, style: const TextStyle(fontSize: 15, color: Sunset.muted)),
              ),
            ],
            onTap: () => showWeatherSheet(context, tripId: trip.id, day: d.day),
          ),
        if (known.length > _shown)
          Container(
            decoration: line,
            alignment: AlignmentDirectional.centerStart,
            child: CardLink(l10n.wxMoreDays(known.length - _shown), onTap: () => context.go('/t/${trip.id}/today')),
          )
        else if (missing.isNotEmpty)
          row(missing.first, onwards: missing.length > 1, [
            Expanded(
              child: Text(
                daysBetween(now, missing.first) == forecastReach + 1
                    ? l10n.wxTomorrow
                    : l10n.wxArrives(_date(DateTime(missing.first.year, missing.first.month, missing.first.day - forecastReach))),
                style: muted,
              ),
            ),
          ]),
        if (known.any((d) => daysBetween(now, d.day) > forecastSolid))
          Container(
            decoration: line,
            padding: const EdgeInsets.only(top: 8),
            child: Text(l10n.wxEstimate, style: const TextStyle(fontSize: 13, height: 1.35, color: Sunset.muted)),
          ),
        const Align(alignment: AlignmentDirectional.centerStart, child: WeatherCredit()),
      ],
    );
  }
}

/// The checklist's progress and its next task, which can be ticked right here.
class _ChecklistCard extends ConsumerStatefulWidget {
  const _ChecklistCard({required this.trip, required this.list});

  final Trip trip;
  final Checklist list;

  @override
  ConsumerState<_ChecklistCard> createState() => _ChecklistCardState();
}

class _ChecklistCardState extends ConsumerState<_ChecklistCard> {
  bool _saving = false;

  Future<void> _tick(ChecklistItem item) async {
    if (_saving) return;
    HapticFeedback.selectionClick();
    _saving = true;
    try {
      await ref.read(checklistActionsProvider).setDone(widget.trip.id, item, true);
      if (mounted) ref.invalidate(checklistProvider(widget.trip.id));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).homeSaveFailed)));
      }
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = widget.list;
    final me = ref.watch(meProvider);
    final members = ref.watch(membersProvider(widget.trip.id)).value ?? const <Member>[];
    final p = list.progressOf(me, ChecklistKind.task);
    final next = list.nextUp(me);
    final due = next?.dueOn(widget.trip);
    void all() => context.push('/t/${widget.trip.id}/checklist');

    return BigCard(
      color: Sunset.ink,
      label: l10n.homeBefore,
      pill: p.total == 0 ? null : l10n.homeOf(p.done, p.total),
      title: list.tasks.isEmpty ? l10n.homeStartList : next?.title ?? l10n.homeAllTasksDone,
      subtitle: next == null
          ? null
          : [
              l10n.homeNextTask,
              if (due != null) l10n.homeDue(dueDate(due)),
              if (ownerOf(members, next) case final owner?) memberName(context.l10n, members, owner, me),
            ].join(' · '),
      progress: p.total == 0 ? null : p.done / p.total,
      actions: [
        if (next != null) CardAction(l10n.homeTaskDone, Icons.check_rounded, () => _tick(next)),
        CardAction(list.tasks.isEmpty ? l10n.homeStart : l10n.homeWholeList, Icons.checklist_rounded, all),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// During

class _During extends ConsumerWidget {
  const _During({required this.data, required this.day, required this.now});

  final TripData data;
  final DateTime day;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trip = data.trip;
    final base = '/t/${trip.id}';
    final stays = ref.watch(staysProvider(trip.id)).value ?? const <Stay>[];
    final docs = ref.watch(documentsProvider(trip.id)).value ?? const <TripDocument>[];
    final expenses = ref.watch(expensesProvider(trip.id)).value;
    final plan = planDay(data, day, now, done: DoneStops.on(ref.watch(doneStopsProvider), day));
    final hotel = hotelOn(stays, day);
    final lastNight = hotelOn(stays, DateTime(day.year, day.month, day.day - 1));

    final n = trip.days.indexWhere((d) => sameDay(d, day)) + 1;
    final night = now.hour >= 17 || !sameDay(now, day);
    final evening = night && (plan.isOver || plan.isEmpty);
    final city = cityName(trip, (hotel ?? lastNight)?.stopIndex) ?? (trip.stops.length > 1 ? null : trip.destination);
    final weekday = _weekday(context, day);

    final next = plan.next;
    final today = documentsFor(data, docs, stays, day);
    final query = _legQuery(plan, lastNight);
    final leg = query == null ? null : ref.watch(legProvider(query)).value;
    final weather = ref.watch(tripWeatherProvider(trip.id));
    final sky = weather.at(now);
    void openWeather() => showWeatherSheet(context, tripId: trip.id, day: sky!.day);
    // The next stop always has a card of its own.
    final later = plan.queue.skip(1).toList();

    return _Page(
      trip: trip,
      title: evening
          ? l10n.homeEvening
          : plan.notStarted && n == 1
          ? l10n.homeSetOff
          : plan.notStarted && now.hour < 11
          ? l10n.homeMorning
          : city == null
          ? sentenceCase(l10n, weekday)
          : sentenceCase(l10n, l10n.homeDayIn(weekday, city)),
      subtitle: [l10n.homeDayOf(n, trip.days.length), if (evening || plan.notStarted) weekday, _date(day)].join(' · '),
      trailing: sky == null || sky.hours.isEmpty
          ? null
          : WeatherChip(day: sky, now: now, onTap: openWeather),
      cards: [
        if (plan.current case final current?)
          _nowCard(context, ref, plan, current, weather)
        else if (next != null)
          _nextBig(context, plan, next, lastNight, leg, weather)
        else if (plan.isOver)
          _overCard(context, night ? hotel : null)
        else
          _freeCard(context, ref),
        if (plan.current != null && next != null) _nextSmall(context, plan, next, lastNight, leg, weather),
        // Only when rain or snow is still ahead today.
        if (sky != null && spellWords(l10n, sky, hour: now.hour) != null) DayWeatherBar(day: sky, hour: now.hour, onTap: openWeather),
        if (later.isNotEmpty)
          PlainCard(
            title: l10n.homeLater,
            trailing: CardLink(l10n.homeFullPlan, onTap: () => context.go('$base/today')),
            children: [
              for (final s in later.take(4)) ..._stopRow(context, s, weather),
              if (later.length > 4)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(l10n.homeMoreStops(later.length - 4), style: const TextStyle(fontSize: 13, color: Sunset.muted)),
                ),
            ],
          ),
        if (today.isNotEmpty && !evening)
          PlainCard(
            title: l10n.homeDocsToday,
            trailing: today.length > 4 ? CardLink(l10n.homeAllDocs, onTap: () => context.push('$base/documents')) : null,
            children: [
              for (final d in today.take(4))
                InfoRow(
                  badge: IconBadge(docIcon(d.kind)),
                  title: d.title,
                  subtitle: d.kind.one(context.l10n),
                  trailing: const OnwardChevron(),
                  // Passports stay behind the wallet's own "tap to show".
                  onTap: () => d.isSensitive ? context.push('$base/documents') : openDocument(context, ref, d),
                ),
            ],
          ),
        _Tiles(
          _spentTile(context, expenses),
          HomeTile(
            icon: Icons.hotel_rounded,
            label: l10n.homeTonight,
            value: hotel?.name ?? (sameDay(day, trip.endDate) ? '–' : stays.where((s) => s.coversNight(day)).firstOrNull?.name ?? l10n.homeNoHotel),
            hint: hotel?.address ?? (hotel != null || sameDay(day, trip.endDate) || stays.any((s) => s.coversNight(day)) ? '' : l10n.homeAddHotel),
            onTap: () => context.push('$base/stays'),
          ),
        ),
        if (evening && !sameDay(day, trip.endDate)) _tomorrow(context, weather),
      ],
    );
  }

  Widget _nowCard(BuildContext context, WidgetRef ref, DayPlan plan, DayStop s, TripWeather weather) {
    final l10n = AppLocalizations.of(context);
    final place = data.place(s.item.placeId);
    final planned = s.item.durationMinutes != null;
    final whole = s.end!.difference(s.start!).inSeconds;
    return BigCard(
      label: planned ? l10n.homeNowUntil(_clock(s.end!)) : l10n.homeNow,
      pill: planned ? l10n.homeLeft(_span(l10n, s.end!.difference(now))) : null,
      title: data.itemTitle(s.item),
      onTap: _opener(context, s.item),
      subtitle: place?.address ?? s.item.notes,
      // What is still ahead of us here.
      footnote: WetLine(weather.during(data, s.item, now, s.end), onCard: true),
      progress: planned && whole > 0 ? now.difference(s.start!).inSeconds / whole : null,
      actions: [
        CardAction(l10n.homeDone, Icons.check_rounded, () {
          HapticFeedback.selectionClick();
          final marks = ref.read(doneStopsProvider.notifier)..set(s.item, true);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(l10n.homeMarkedDone(data.itemTitle(s.item))),
                action: SnackBarAction(label: l10n.undo, onPressed: () => marks.set(s.item, false)),
              ),
            );
        }),
        _late(context, plan),
      ],
    );
  }

  CardAction _late(BuildContext context, DayPlan plan) =>
      CardAction(AppLocalizations.of(context).homeLate, Icons.more_time_rounded, () => showLateSheet(context, data: data, plan: plan, day: day));

  Widget _nextBig(BuildContext context, DayPlan plan, DayStop s, Stay? lastNight, RouteLeg? leg, TripWeather weather) {
    final l10n = AppLocalizations.of(context);
    final place = data.place(s.item.placeId);
    return BigCard(
      label: s.start == null
          ? l10n.homeNextAnytime
          : plan.previous == null
          ? l10n.homeFirstAt(_clock(s.start!))
          : l10n.homeNextAt(_clock(s.start!)),
      pill: s.start == null ? null : _leaveLabel(l10n, leg, s.start!) ?? l10n.homeIn(_span(l10n, s.start!.difference(now))),
      title: data.itemTitle(s.item),
      onTap: _opener(context, s.item),
      subtitle: [_way(l10n, leg) ?? _leg(l10n, _origin(plan, lastNight), place), place?.address ?? s.item.notes].nonNulls.join(' · '),
      footnote: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [WetLine(weather.during(data, s.item, s.start, s.end), onCard: true), ?_credits(leg, const Color(0xCCFFFFFF))],
      ),
      actions: [
        if (place != null && place.hasLocation) CardAction(l10n.homeNavigate, Icons.directions_rounded, () => _open(_directions(place, leg))),
        if (s.start != null)
          _late(context, plan)
        else if (place != null)
          CardAction(l10n.homeDetails, Icons.info_outline_rounded, () => showPlaceSheet(context, tripId: data.trip.id, placeId: place.id))
        else
          CardAction(l10n.homeFullPlan, Icons.calendar_month_rounded, () => context.go('/t/${data.trip.id}/today')),
      ],
    );
  }

  Widget _nextSmall(BuildContext context, DayPlan plan, DayStop s, Stay? lastNight, RouteLeg? leg, TripWeather weather) {
    final l10n = AppLocalizations.of(context);
    final place = data.place(s.item.placeId);
    final leave = s.start == null ? null : _leaveLabel(l10n, leg, s.start!);
    final way = _way(l10n, leg) ?? _leg(l10n, _origin(plan, lastNight), place);
    return PlainCard(
      children: [
        Text(
          s.start == null ? l10n.homeNextAnytime : l10n.homeNextAt(_clock(s.start!)),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Sunset.muted),
        ),
        InfoRow(
          badge: stopBadge(data, s.item),
          title: data.itemTitle(s.item),
          subtitle: way == null ? place?.address ?? s.item.notes : [leave, way].nonNulls.join(' · '),
          strong: leave != null,
          onTap: _opener(context, s.item),
          trailing: place == null || !place.hasLocation
              ? null
              : IconButton.filledTonal(
                  tooltip: l10n.homeNavigateTo(place.name),
                  style: IconButton.styleFrom(backgroundColor: Sunset.violetTint, foregroundColor: Sunset.violet, fixedSize: const Size.square(48)),
                  icon: const Icon(Icons.directions_rounded),
                  onPressed: () => _open(_directions(place, leg)),
                ),
        ),
        WetLine(weather.during(data, s.item, s.start, s.end)),
        ?_credits(leg, Sunset.muted),
      ],
    );
  }

  /// What tapping a stop opens: its place, or a note's own sheet.
  VoidCallback? _opener(BuildContext context, ItineraryItem item) {
    if (data.place(item.placeId) case final place?) return () => showPlaceSheet(context, tripId: data.trip.id, placeId: place.id);
    if (item.kind == 'note') return () => showNoteSheet(context, data.trip.id, day: item.day, note: item);
    return null;
  }

  Widget _overCard(BuildContext context, Stay? hotel) {
    final l10n = AppLocalizations.of(context);
    if (hotel == null) {
      return BigCard(
        color: Sunset.ink,
        label: l10n.homeDayDone,
        title: l10n.homeDayDoneHint,
        actions: [CardAction(l10n.homeFullPlan, Icons.calendar_month_rounded, () => context.go('/t/${data.trip.id}/today'))],
      );
    }
    return BigCard(
      color: Sunset.ink,
      label: l10n.homeBackToHotel,
      title: hotel.name,
      subtitle: hotel.address,
      actions: [
        CardAction(l10n.homeNavigate, Icons.directions_rounded, () => _open(hotel.hasLocation ? directionsUri(hotel.lat!, hotel.lng!) : stayMapsUri(hotel, data.trip))),
        if (hotel.phone case final phone? when phone.isNotEmpty) CardAction(l10n.homeCall, Icons.call_rounded, () => launchUrl(Uri(scheme: 'tel', path: phone))),
      ],
    );
  }

  Widget _freeCard(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final base = '/t/${data.trip.id}';
    return BigCard(
      title: l10n.homeFreeDay,
      subtitle: l10n.homeFreeDayHint(_unplanned(data, ref).length),
      actions: [
        CardAction(l10n.homeOpenPool, Icons.star_rounded, () => context.go('$base/pool')),
        CardAction(l10n.homeToPlan, Icons.calendar_month_rounded, () => context.go('$base/today')),
      ],
    );
  }

  /// A stop with its weather, and a line under it when it will be wet.
  List<Widget> _stopRow(BuildContext context, DayStop s, TripWeather weather) {
    final l10n = AppLocalizations.of(context);
    final place = data.place(s.item.placeId);
    final wx = weather.during(data, s.item, s.start, s.end);
    return [
      InfoRow(
        leading: SizedBox(
          width: 46,
          child: Text(s.start == null ? '–' : _clock(s.start!), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ),
        badge: stopBadge(data, s.item),
        title: data.itemTitle(s.item),
        subtitle: [if (s.start == null) l10n.homeAnytime, place?.category.label(context.l10n) ?? s.item.notes].nonNulls.join(' · '),
        onTap: _opener(context, s.item),
        trailing: wx == null ? null : StopTemp(wx),
      ),
      if (wx?.wet != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: WetLine(wx)),
    ];
  }

  Widget _spentTile(BuildContext context, List<Expense>? all) {
    final l10n = AppLocalizations.of(context);
    final list = [for (final e in all ?? const <Expense>[]) if (sameDay(e.spentOn, day)) e];
    final home = data.trip.homeCurrency;
    // In the money it was paid in, when it was all the same one.
    final paid = {for (final e in list) e.currency};
    return HomeTile(
      icon: Icons.receipt_long_rounded,
      label: l10n.homeSpentToday,
      ltrValue: true,
      value: all == null
          ? '…'
          : paid.length == 1
          ? formatWhole(context.l10n, list.fold(0, (s, e) => s + e.amount), paid.single)
          : formatWhole(context.l10n, sumHome(list), home),
      hint: '${l10n.homeAddExpense} +',
      onTap: () => context.push('/t/${data.trip.id}/expenses?add=1'),
    );
  }

  Widget _tomorrow(BuildContext context, TripWeather weather) {
    final l10n = AppLocalizations.of(context);
    final tomorrow = DateTime(day.year, day.month, day.day + 1);
    // Midnight: nothing of tomorrow has started, so its whole plan is ahead.
    final plan = planDay(data, tomorrow, tomorrow.subtract(const Duration(minutes: 1)));
    final untimed = [for (final i in data.itemsOn(tomorrow)) if (i.startTime == null) DayStop(i, null, null)];
    final stops = [...plan.queue, ...untimed];
    return PlainCard(
      title: stops.isEmpty ? l10n.homeTomorrowFree : l10n.homeTomorrow(_weekday(context, tomorrow)),
      trailing: CardLink(l10n.homeFullPlan, onTap: () => context.go('/t/${data.trip.id}/today')),
      children: [
        if (weather.day(tomorrow) case final w?)
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 4),
            child: DayWeatherBar(day: w, onTap: () => showWeatherSheet(context, tripId: data.trip.id, day: tomorrow)),
          ),
        for (final s in stops.take(3)) ..._stopRow(context, s, weather),
        if (stops.length > 3)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(l10n.homeMoreStops(stops.length - 3), style: const TextStyle(fontSize: 13, color: Sunset.muted)),
          ),
      ],
    );
  }

  /// Where we set out from to the next stop: the stop that is on, else the last one left that has a
  /// location (a note has none), else the hotel we woke up in.
  Place? _origin(DayPlan plan, Stay? lastNight) {
    for (final s in [?plan.current, ...plan.behind.reversed]) {
      final place = data.place(s.item.placeId);
      if (place != null && place.hasLocation) return place;
    }
    return _asPlace(lastNight);
  }

  /// The route to ask for: only the one to the next timed stop, to spare the free quota.
  LegQuery? _legQuery(DayPlan plan, Stay? lastNight) {
    final next = plan.next;
    final from = _origin(plan, lastNight);
    final to = data.place(next?.item.placeId);
    if (next?.start == null || from == null || to == null || !to.hasLocation || from.id == to.id) return null;
    final straight = straightMeters(from, to);
    if (straight < 40) return null;
    final mode = next!.item.travelMode ?? (straight <= walkSuggestMeters ? TravelMode.walk : TravelMode.transit);
    return (
      tripId: data.trip.id,
      fromLat: from.lat!,
      fromLng: from.lng!,
      toLat: to.lat!,
      toLng: to.lng!,
      mode: mode,
      arrive: mode == TravelMode.transit ? isoWithOffset(next.start!) : null,
    );
  }

  /// "לצאת ב־13:20", or that it is time to go. Null without a route.
  String? _leaveLabel(AppLocalizations l10n, RouteLeg? leg, DateTime start) {
    if (leg == null) return null;
    final leave = leg.leaveBy(start);
    return leave.isAfter(now) ? l10n.homeLeaveAt(_clock(leave)) : l10n.homeLeaveNow;
  }

  /// "8 דק׳ הליכה", "קו 2 · 12 דק׳".
  static String? _way(AppLocalizations l10n, RouteLeg? leg) => leg == null
      ? null
      : leg.lines.isNotEmpty
      ? '${l10n.homeLines(leg.lines.length, leg.lines.join(', '))} · ${l10n.homeMinutes(leg.minutes)}'
      : leg.mode == TravelMode.car
      ? l10n.homeDriveExact(leg.minutes)
      : l10n.homeWalkExact(leg.minutes);

  static Widget? _credits(RouteLeg? leg, Color color) => leg == null || leg.credits.isEmpty ? null : RouteCredits(leg.credits, color: color);

  static Uri _directions(Place to, RouteLeg? leg) => directionsUri(
    to.lat!,
    to.lng!,
    travelMode: switch (leg?.mode) {
      null => null,
      TravelMode.walk => 'walking',
      TravelMode.transit => 'transit',
      TravelMode.car => 'driving',
    },
  );

  /// "כ־8 דק׳ הליכה", from the straight-line distance.
  static String? _leg(AppLocalizations l10n, Place? from, Place? to) {
    final leg = legBetween(from, to);
    if (leg == null) return null;
    return leg.walk ? l10n.homeWalk(leg.minutes) : l10n.homeRide(leg.minutes);
  }

  static Place? _asPlace(Stay? s) =>
      s == null || !s.hasLocation ? null : Place(id: 'stay-${s.id}', name: s.name, category: PlaceCategory.other, lat: s.lat, lng: s.lng);
}

// ---------------------------------------------------------------------------
// After

class _After extends ConsumerWidget {
  const _After({required this.data, required this.now});

  final TripData data;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trip = data.trip;
    final base = '/t/${trip.id}';
    final expenses = ref.watch(expensesProvider(trip.id)).value;
    final members = ref.watch(membersProvider(trip.id)).value;
    final missed = _unplanned(data, ref).length;
    final stops = data.items.where((i) => i.kind == 'place' || i.kind == 'note').length;

    return _Page(
      trip: trip,
      title: l10n.homeAfterTitle,
      subtitle: _whereAndWhen(trip),
      cards: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          decoration: BoxDecoration(color: Sunset.violet, borderRadius: BorderRadius.circular(28)),
          child: Row(
            children: [
              for (final (value, label) in [
                ('$stops', l10n.homeStops),
                ('${trip.days.length}', l10n.homeDays),
                (expenses == null ? '…' : '${expenses.length}', l10n.homeExpenses),
              ])
                Expanded(
                  child: Column(
                    children: [
                      Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                      Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (expenses != null && members != null && expenses.isNotEmpty) _settle(context, ref, expenses, members),
        if (missed > 0)
          PlainCard(
            title: l10n.homeMissed,
            trailing: CardLink(l10n.homeOpenPool, onTap: () => context.go('$base/pool')),
            children: [Text(l10n.homeMissedHint(missed), style: const TextStyle(fontSize: 14, color: Sunset.muted))],
          ),
        PlainCard(
          onTap: () => openNewTrip(context),
          children: [
            InfoRow(
              badge: const IconBadge(Icons.flight_takeoff_rounded, bg: Sunset.sun, fg: Sunset.ink),
              title: l10n.homeWhereNext,
              subtitle: l10n.newTrip,
              trailing: const OnwardChevron(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _settle(BuildContext context, WidgetRef ref, List<Expense> expenses, List<Member> members) {
    final l10n = AppLocalizations.of(context);
    final home = data.trip.homeCurrency;
    final ledger = Ledger(data: data, expenses: expenses, members: members, me: ref.watch(meProvider));
    // The split is between two people, as on the expenses screen.
    final pair = members.length == 2;
    final balance = pair ? settle(expenses, members[0].userId, members[1].userId) : null;
    return PlainCard(
      title: pair ? l10n.homeSettle : l10n.homeSpentTotal,
      trailing: pair && balance == null
          ? null
          : Text(
              formatWhole(context.l10n, balance?.amount ?? sumHome(expenses), home),
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
      children: [
        if (pair)
          Text(
            balance == null ? l10n.homeEven : l10n.homeOwes(ledger.nameOf(context.l10n, balance.from), ledger.nameOf(context.l10n, balance.to)),
            style: const TextStyle(fontSize: 14, color: Sunset.muted),
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: Sunset.coralTint, foregroundColor: const Color(0xFF8E0F2B), minimumSize: const Size.fromHeight(48)),
          onPressed: () => context.push('/t/${data.trip.id}/expenses'),
          icon: const Icon(Icons.receipt_long_rounded, size: 20),
          label: Text(l10n.homeAllExpenses),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

/// Two tiles of one height, side by side.
class _Tiles extends StatelessWidget {
  const _Tiles(this.a, this.b);

  final Widget a;
  final Widget b;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)],
    ),
  );
}

/// Pool places that aren't on any day.
List<Place> _unplanned(TripData data, WidgetRef ref) {
  final hidden = ref.watch(hiddenPlacesProvider);
  final planned = {for (final i in data.items) i.placeId};
  return [for (final p in data.places) if (!planned.contains(p.id) && !hidden.contains(p.id)) p];
}
