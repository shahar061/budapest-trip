import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/maps_link.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../place/place_sheet.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/category.dart';
import '../widgets/onward_chevron.dart';
import 'map_canvas.dart';
import 'map_focus.dart';

/// מפה: a day's stops in order, joined by a line, or every place in the pool. Cards along the
/// bottom follow the pins; tapping one opens the place's details, and its button opens directions in
/// Google Maps.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key, required this.tripId, this.now, this.canvas = MapCanvas.new});

  final String tripId;

  /// For tests: the clock that picks today's day.
  final DateTime? now;

  /// The map itself. Tests swap the native map out.
  final MapCanvasBuilder canvas;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  /// The day shown, or null for the whole pool. Unset until the trip loads.
  DateTime? _day;
  bool _dayPicked = false;
  int _selected = 0;

  /// The place asked for from its details, until another day is picked.
  MapFocus? _focus;
  final _pages = PageController(viewportFraction: 0.86);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _pickDay(DateTime? day) {
    HapticFeedback.selectionClick();
    setState(() {
      _day = day;
      _selected = 0;
      _focus = null;
    });
    if (_pages.hasClients) _pages.jumpToPage(0);
  }

  void _select(int i, {bool fromPin = false}) {
    if (i == _selected) return;
    setState(() => _selected = i);
    if (fromPin && _pages.hasClients) {
      HapticFeedback.selectionClick();
      _pages.animateToPage(i, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
    }
  }

  /// What the map shows: the day's located stops in order, or every located place.
  List<MapPin> _pins(TripData data) {
    if (_day == null) {
      return [for (final p in data.places.where((p) => p.hasLocation)) MapPin(place: p)];
    }
    final pins = <MapPin>[];
    for (final item in data.itemsOn(_day!)) {
      final p = data.place(item.placeId);
      if (p != null && p.hasLocation) pins.add(MapPin(place: p, number: pins.length + 1, time: item.startTime));
    }
    return pins;
  }

  /// Selects the place asked for: on the day shown when it is there, else in the whole pool.
  void _showFocus(MapFocus focus, TripData data) {
    int at() => _pins(data).indexWhere((p) => p.place.id == focus.placeId);
    final day = _day;
    var i = at();
    if (i < 0) {
      _day = null;
      i = at();
    }
    if (i < 0) {
      _day = day; // no longer in the pool, or without a location
    } else {
      _selected = i;
      _focus = focus;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(mapFocusProvider.notifier).done(focus);
      if (i >= 0 && _pages.hasClients) _pages.jumpToPage(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(tripDataProvider(widget.tripId));
    final focus = ref.watch(mapFocusProvider);
    return Scaffold(
      body: AsyncView(
        value: data,
        onRetry: () => ref.invalidate(tripDataProvider(widget.tripId)),
        builder: (data) {
          if (!_dayPicked) {
            final now = widget.now ?? DateTime.now();
            _day = data.trip.days.where((d) => sameDay(d, now)).firstOrNull;
            _dayPicked = true;
          }
          if (focus != null && !identical(focus, _focus)) _showFocus(focus, data);
          final pins = _pins(data);
          final selected = pins.isEmpty ? null : _selected.clamp(0, pins.length - 1);
          final top = MediaQuery.paddingOf(context).top;

          return Stack(
            children: [
              Positioned.fill(
                child: widget.canvas(
                  center: data.trip.lat == null ? null : (lat: data.trip.lat!, lng: data.trip.lng!),
                  pins: pins,
                  route: _day != null,
                  selected: selected,
                  focus: _focus,
                  onPinTap: (i) => _select(i, fromPin: true),
                ),
              ),
              Positioned(
                top: top + 10,
                left: 0,
                right: 0,
                child: _DayBar(days: data.trip.days, day: _day, onPick: _pickDay),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 100,
                child: pins.isEmpty
                    ? _Empty(day: _day != null)
                    : SizedBox(
                        height: 112,
                        child: PageView.builder(
                          controller: _pages,
                          itemCount: pins.length,
                          onPageChanged: _select,
                          itemBuilder: (context, i) => _PinCard(
                            pin: pins[i],
                            selected: i == selected,
                            onTap: () => showPlaceSheet(context, tripId: widget.tripId, placeId: pins[i].place.id),
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.days, required this.day, required this.onPick});

  final List<DateTime> days;
  final DateTime? day;
  final ValueChanged<DateTime?> onPick;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        _Pill(label: 'כל המאגר', icon: Icons.star_rounded, selected: day == null, onTap: () => onPick(null)),
        for (final (i, d) in days.indexed)
          _Pill(label: 'יום ${i + 1} · ${DateFormat('d.M').format(d)}', selected: day != null && sameDay(d, day!), onTap: () => onPick(d)),
      ],
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.selected, required this.onTap, this.icon});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 8),
    child: Material(
      color: selected ? Sunset.coral : Colors.white,
      shape: const StadiumBorder(),
      elevation: 3,
      shadowColor: const Color(0x331B1036),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 18, color: selected ? Colors.white : Sunset.sun), const SizedBox(width: 6)],
              Text(
                label,
                style: TextStyle(fontWeight: FontWeight.w700, color: selected ? Colors.white : Sunset.ink),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PinCard extends StatelessWidget {
  const _PinCard({required this.pin, required this.selected, required this.onTap});

  final MapPin pin;
  final bool selected;

  /// Opens the place's details.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = pin.place;
    final look = categoryLook(p.category);
    return AnimatedScale(
      scale: selected ? 1 : 0.94,
      duration: const Duration(milliseconds: 200),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [BoxShadow(color: Color(0x261B1036), blurRadius: 18, offset: Offset(0, 6))],
        ),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 88,
                    decoration: BoxDecoration(color: look.bg, borderRadius: BorderRadius.circular(16)),
                    alignment: Alignment.center,
                    child: pin.number == null
                        ? Icon(look.icon, color: look.fg, size: 30)
                        : Text(
                            '${pin.number}',
                            style: TextStyle(color: look.fg, fontWeight: FontWeight.w800, fontSize: 28),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                              ),
                            ),
                            const SizedBox(width: 2),
                            const OnwardChevron(color: Sunset.muted),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (pin.time != null) pin.time!,
                            p.category.label,
                            if (p.address != null) p.address!,
                          ].join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Sunset.muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'ניווט',
                    style: IconButton.styleFrom(
                      backgroundColor: Sunset.violet,
                      foregroundColor: Colors.white,
                      fixedSize: const Size.square(48),
                    ),
                    icon: const Icon(Icons.directions_rounded),
                    onPressed: () => launchUrl(directionsUri(p.lat!, p.lng!), mode: LaunchMode.externalApplication),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.day});

  final bool day;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 20),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
    child: Row(
      children: [
        const CircleAvatar(backgroundColor: Sunset.sun, foregroundColor: Sunset.ink, child: Icon(Icons.wrong_location_rounded)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            day ? 'אין ביום הזה מקומות עם מיקום. הוסיפו מקומות מהמאגר או בכפתור הפלוס.' : 'אין עדיין מקומות עם מיקום במאגר.',
            style: const TextStyle(height: 1.4),
          ),
        ),
      ],
    ),
  );
}
