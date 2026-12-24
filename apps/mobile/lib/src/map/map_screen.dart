import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../data/maps_link.dart';
import '../data/models.dart';
import '../data/place_search.dart';
import '../data/providers.dart';
import '../place/place_sheet.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/category.dart';
import '../widgets/onward_chevron.dart';
import 'map_canvas.dart';
import 'map_focus.dart';
import 'map_search.dart';

/// מפה: a day's stops in order, joined by a line, or every place in the pool. Cards along the
/// bottom follow the pins; tapping one opens the place's details, and its button opens directions in
/// Google Maps. The bar on top searches the whole pool; the categories under it narrow the pins.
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

  /// The categories shown, or empty for all of them.
  final _categories = <PlaceCategory>{};
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _chips = ScrollController();

  /// What's typed in the search. Kept apart from [_search], which can't change during a build.
  String _query = '';

  bool get _searching => _query.trim().isNotEmpty;

  @override
  void dispose() {
    _pages.dispose();
    _search.dispose();
    _searchFocus.dispose();
    _chips.dispose();
    super.dispose();
  }

  void _pickDay(DateTime? day) {
    HapticFeedback.selectionClick();
    setState(() {
      _day = day;
      _selected = 0;
      _focus = null;
    });
    _syncCards();
  }

  void _toggleCategory(PlaceCategory c) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_categories.remove(c)) _categories.add(c);
      _selected = 0;
    });
    _syncCards();
    // Picked categories move to the front of the row.
    if (_chips.hasClients) {
      _chips.animateTo(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOutCubic);
    }
  }

  void _clearCategories() {
    HapticFeedback.selectionClick();
    setState(() {
      _categories.clear();
      _selected = 0;
    });
    _syncCards();
  }

  void _clearSearch() {
    _search.clear();
    _searchFocus.unfocus();
    setState(() => _query = '');
    _syncCards();
  }

  /// Shows a search result on the map. A place with no location opens its details, where one can
  /// be found.
  void _openResult(TripData data, Place place) {
    HapticFeedback.selectionClick();
    _searchFocus.unfocus();
    if (place.hasLocation) {
      setState(() => _showFocus(MapFocus(place.id), data));
    } else {
      showPlaceSheet(context, tripId: widget.tripId, placeId: place.id);
    }
  }

  /// Brings the cards to the selected pin once they're laid out: they leave the screen while
  /// searching, and a new filter changes how many there are.
  void _syncCards() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _pages.hasClients) _pages.jumpToPage(_selected);
  });

  void _select(int i, {bool fromPin = false}) {
    if (i == _selected) return;
    setState(() {
      _selected = i;
    });
    if (fromPin && _pages.hasClients) {
      HapticFeedback.selectionClick();
      _pages.animateToPage(i, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
    }
  }

  /// The day's located stops in order, or every located place, in all categories.
  List<MapPin> _allPins(TripData data) {
    final hidden = ref.read(hiddenPlacesProvider);
    if (_day == null) {
      return [for (final p in data.places) if (p.hasLocation && !hidden.contains(p.id)) MapPin(place: p)];
    }
    final pins = <MapPin>[];
    for (final item in data.itemsOn(_day!)) {
      final p = data.place(item.placeId);
      if (p != null && p.hasLocation && !hidden.contains(p.id)) {
        pins.add(MapPin(place: p, number: pins.length + 1, time: item.startTime));
      }
    }
    return pins;
  }

  /// [_allPins] in the picked categories. A day's stops keep their numbers.
  List<MapPin> _pins(TripData data) => [
    for (final p in _allPins(data)) if (_categories.isEmpty || _categories.contains(p.place.category)) p,
  ];

  /// Selects the place asked for: on the day shown when it is there, else in the whole pool. Leaves
  /// the search, and the categories too if they'd hide it.
  void _showFocus(MapFocus focus, TripData data) {
    final place = data.place(focus.placeId);
    final found = place != null && place.hasLocation && !ref.read(hiddenPlacesProvider).contains(place.id);
    if (found) {
      _query = '';
      if (!_categories.contains(place.category)) _categories.clear();
      int at() => _pins(data).indexWhere((p) => p.place.id == place.id);
      if (at() < 0) _day = null;
      _selected = at();
      _focus = focus;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(mapFocusProvider.notifier).done(focus);
      if (!found) return;
      _search.clear();
      if (_pages.hasClients) _pages.jumpToPage(_selected);
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(tripDataProvider(widget.tripId));
    final hidden = ref.watch(hiddenPlacesProvider);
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
          final all = _allPins(data);
          final searching = _searching;
          final results = searching
              ? searchPlaces(data.places.where((p) => !hidden.contains(p.id)), _query)
              : const <Place>[];
          final pins = searching
              ? [for (final p in results) if (p.hasLocation) MapPin(place: p)]
              : _pins(data);
          final selected = searching || pins.isEmpty ? null : _selected.clamp(0, pins.length - 1);
          final top = MediaQuery.paddingOf(context).top + 10;

          return LayoutBuilder(
            builder: (context, box) => Stack(
              children: [
                Positioned.fill(
                  child: widget.canvas(
                    center: data.trip.lat == null ? null : (lat: data.trip.lat!, lng: data.trip.lng!),
                    pins: pins,
                    route: _day != null && !searching,
                    selected: selected,
                    focus: _focus,
                    onPinTap: (i) => searching ? _openResult(data, pins[i].place) : _select(i, fromPin: true),
                  ),
                ),
                if (!searching)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 100,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_categories.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: MapFilterCount(shown: pins.length, total: all.length, onClear: _clearCategories),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (pins.isEmpty)
                          _Empty(day: _day != null, filtered: all.isNotEmpty)
                        else
                          SizedBox(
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
                      ],
                    ),
                  ),
                Positioned(
                  top: top,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: MapSearchBar(
                          controller: _search,
                          searching: _query.isNotEmpty,
                          focusNode: _searchFocus,
                          onChanged: (v) => setState(() => _query = v),
                          onClear: _clearSearch,
                          days: data.trip.days,
                          day: _day,
                          onDay: _pickDay,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (searching)
                        ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: math.max(64, box.maxHeight - top - 76)),
                          child: MapSearchResults(
                            data: data,
                            results: results,
                            query: _query,
                            onPick: (p) => _openResult(data, p),
                          ),
                        )
                      else
                        MapCategoryBar(
                          controller: _chips,
                          counts: {
                            for (final c in PlaceCategory.values) c: all.where((p) => p.place.category == c).length,
                          },
                          picked: _categories,
                          onToggle: _toggleCategory,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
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
  const _Empty({required this.day, required this.filtered});

  final bool day;

  /// There are places here, only not in the picked categories.
  final bool filtered;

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
            filtered
                ? AppLocalizations.of(context).mapNoneInCategories
                : day
                ? 'אין ביום הזה מקומות עם מיקום. הוסיפו מקומות מהמאגר או בכפתור הפלוס.'
                : 'אין עדיין מקומות עם מיקום במאגר.',
            style: const TextStyle(height: 1.4),
          ),
        ),
      ],
    ),
  );
}
