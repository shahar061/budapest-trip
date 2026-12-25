import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/maps_link.dart';
import '../data/models.dart';
import '../data/place_match.dart';
import '../data/place_sources.dart';
import '../data/providers.dart';
import '../data/errors.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/category.dart';

/// Opens the "new place" sheet. Resolves to the saved place, or null if closed. With a [day], the
/// place starts out set for it, at [sortOrder], [startTime] and [part] of the day when given.
Future<Place?> showAddPlaceSheet(
  BuildContext context,
  String tripId, {
  DateTime? day,
  double? sortOrder,
  String? startTime,
  DayPart? part,
}) => showModalBottomSheet<Place>(
  context: context,
  // Over the bottom bar, not under it.
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  backgroundColor: Sunset.ground,
  builder: (context) => AddPlaceSheet(tripId: tripId, day: day, sortOrder: sortOrder, startTime: startTime, part: part),
);

/// Add a place: find it by name (the web app's place search) or a Google Maps link, pick a
/// category, and optionally put it straight on a day.
class AddPlaceSheet extends ConsumerStatefulWidget {
  const AddPlaceSheet({super.key, required this.tripId, this.day, this.sortOrder, this.startTime, this.part});

  final String tripId;
  final DateTime? day;

  /// Where on [day] it goes; the end of the day when null.
  final double? sortOrder;
  final String? startTime;
  final DayPart? part;

  @override
  ConsumerState<AddPlaceSheet> createState() => _AddPlaceSheetState();
}

class _AddPlaceSheetState extends ConsumerState<AddPlaceSheet> {
  final _name = TextEditingController();
  final _notes = TextEditingController();
  final _link = TextEditingController();
  PlaceCategory _category = PlaceCategory.food;
  late DateTime? _day = widget.day;

  /// The picked search result or map link point.
  ({double lat, double lng, String? address})? _spot;
  List<PlaceMatch>? _results;

  /// A pool place the user said this is not, so it isn't offered again.
  final _notThese = <String>{};
  bool _searching = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _name.text.trim();
    if (q.length < 2) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _searching = true;
      _error = null;
      _results = null;
    });
    final api = ref.read(webApiProvider);
    try {
      if (isWebLink(q)) {
        final p = await api.resolveMapsLink(widget.tripId, q);
        if (!mounted) return;
        setState(() {
          _spot = (lat: p.lat, lng: p.lng, address: null);
          _name.text = p.name ?? '';
        });
      } else {
        final results = await api.searchPlaces(widget.tripId, q);
        if (!mounted) return;
        setState(() => _results = results);
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e, context.l10n));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _pick(PlaceMatch m) {
    HapticFeedback.selectionClick();
    setState(() {
      _name.text = m.name;
      _spot = (lat: m.lat, lng: m.lng, address: m.address);
      _results = null;
    });
  }

  /// The pool place being typed in again, if it looks like one.
  Place? _existing(TripData? data) {
    final name = _name.text.trim();
    // Results still showing means the place isn't chosen yet.
    if (data == null || name.length < 2 || isWebLink(name) || _results != null) return null;
    final hidden = ref.watch(hiddenPlacesProvider);
    return findInPool(
      [name],
      data.places.where((p) => !hidden.contains(p.id) && !_notThese.contains(p.id)),
      lat: _spot?.lat,
      lng: _spot?.lng,
      cities: [...data.trip.stops, ?data.trip.destination],
    );
  }

  /// Adds the link, the note and the day to a place that is already in the pool.
  Future<void> _update(TripData data, Place place) async {
    final link = _link.text.trim();
    if (link.isNotEmpty && !isWebLink(link)) {
      setState(() => _error = context.l10n.notALink);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final slot = _day != null && widget.day != null && sameDay(_day!, widget.day!);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    // Outlives the sheet, which can be closed while this is saving.
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      final actions = container.read(tripActionsProvider);
      await actions.addToPlace(tripId: widget.tripId, place: place, link: link, note: _notes.text);
      // Saved: a second try after a failure below must not add them again.
      _link.clear();
      _notes.clear();
      if (_day case final day?) {
        await actions.addToDay(
          tripId: widget.tripId,
          placeId: place.id,
          day: day,
          sortOrder: (slot ? widget.sortOrder : null) ?? data.nextSortOrder(day),
          startTime: slot ? widget.startTime : null,
          part: slot ? widget.part : null,
        );
      }
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context, place);
      messenger.showSnackBar(SnackBar(content: Text(l10n.placeUpdated(place.name))));
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.saveFailed);
    } finally {
      container
        ..invalidate(tripDataProvider(widget.tripId))
        ..invalidate(tripSourcesProvider(widget.tripId))
        ..invalidate(importsProvider(widget.tripId));
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save(TripData? data) async {
    final name = _name.text.trim();
    if (name.isEmpty || isWebLink(name)) {
      setState(() => _error = context.l10n.placeNeedsName);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    // Another day picked in the sheet drops the slot it was opened for.
    final slot = _day != null && widget.day != null && sameDay(_day!, widget.day!);
    try {
      final place = await ref
          .read(tripActionsProvider)
          .addPlace(
            tripId: widget.tripId,
            name: name,
            category: _category,
            address: _spot?.address,
            lat: _spot?.lat,
            lng: _spot?.lng,
            notes: _notes.text,
            day: _day,
            sortOrder: _day == null ? null : (slot ? widget.sortOrder : null) ?? data?.nextSortOrder(_day!),
            startTime: slot ? widget.startTime : null,
            part: slot ? widget.part : null,
          );
      ref.invalidate(tripDataProvider(widget.tripId));
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context, place);
    } catch (e) {
      if (mounted) setState(() => _error = context.l10n.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(tripDataProvider(widget.tripId)).value;
    final text = Theme.of(context).textTheme;
    final spot = _spot;
    final existing = _existing(data);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.addPlace, style: text.headlineMedium),
            const SizedBox(height: 14),
            TextField(
              controller: _name,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              // Renaming a found place (say, to Hebrew) keeps its location; the ✕ drops it.
              // Rebuilds each time, to notice a place that is already in the pool.
              onChanged: (_) => setState(() => _results = null),
              decoration: fieldDecoration(
                context.l10n.placeNameOrLink,
                prefixIcon: const Icon(Icons.place_rounded),
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                      )
                    : IconButton(tooltip: context.l10n.search, icon: const Icon(Icons.search_rounded), onPressed: _search),
              ),
            ),
            if (spot != null) ...[
              const SizedBox(height: 10),
              _SpotBadge(address: spot.address, onClear: () => setState(() => _spot = null)),
            ] else if (_results != null) ...[
              const SizedBox(height: 10),
              _Results(results: _results!, trip: data?.trip, onPick: _pick),
            ],
            if (existing != null) ...[
              const SizedBox(height: 12),
              _AlreadyThere(place: existing),
            ] else ...[
              const SizedBox(height: 18),
              Text(context.l10n.placeCategory, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in PlaceCategory.values)
                    PillChip(
                      label: c.label(context.l10n),
                      icon: categoryLook(c).icon,
                      selected: _category == c,
                      onTap: () => setState(() => _category = c),
                    ),
                ],
              ),
            ],
            if (data != null) ...[
              const SizedBox(height: 18),
              Text(context.l10n.placePlanDay, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: PillChip(
                        label: existing == null ? context.l10n.placePoolOnly : context.l10n.placeNoDay,
                        selected: _day == null,
                        onTap: () => setState(() => _day = null),
                      ),
                    ),
                    for (final (i, d) in data.trip.days.indexed)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: PillChip(
                          label: context.l10n.noteDayChip(i + 1, DateFormat('d.M').format(d)),
                          selected: _day != null && sameDay(_day!, d),
                          onTap: () => setState(() => _day = d),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            if (existing != null) ...[
              Text(context.l10n.placeWhatToAdd, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              TextField(
                controller: _link,
                keyboardType: TextInputType.url,
                textDirection: TextDirection.ltr,
                decoration: fieldDecoration(context.l10n.placeLinkHint, prefixIcon: const Icon(Icons.link_rounded)),
              ),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _notes,
              minLines: 1,
              maxLines: 3,
              maxLength: 2000,
              buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
              decoration: fieldDecoration(context.l10n.notesOptional, prefixIcon: const Icon(Icons.notes_rounded)),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 18),
            if (existing != null) ...[
              ListenableBuilder(
                listenable: Listenable.merge([_link, _notes]),
                builder: (context, _) {
                  final nothing = _day == null && _link.text.trim().isEmpty && _notes.text.trim().isEmpty;
                  return FilledButton(
                    onPressed: _saving || nothing ? null : () => _update(data!, existing),
                    child: Text(_saving ? context.l10n.saving : context.l10n.placeUpdateExisting),
                  );
                },
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: _saving ? null : () => setState(() => _notThese.add(existing.id)),
                child: Text(context.l10n.placeIsOther),
              ),
            ] else
              FilledButton(
                onPressed: _saving ? null : () => _save(data),
                child: Text(
                  _saving
                      ? context.l10n.saving
                      : _day == null
                      ? context.l10n.addToPool
                      : context.l10n.placeAddToDay,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shown instead of the category when the place is already in the pool.
class _AlreadyThere extends StatelessWidget {
  const _AlreadyThere({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final look = categoryLook(place.category);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Sunset.mintTint, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_rounded, size: 20, color: Sunset.mintInk),
              const SizedBox(width: 8),
              Text(
                context.l10n.placeAlready,
                style: const TextStyle(color: Sunset.mintInk, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                CircleAvatar(backgroundColor: look.bg, foregroundColor: look.fg, child: Icon(look.icon)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(place.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      Text(
                        [place.category.label(context.l10n), ?place.address].join(' · '),
                        style: const TextStyle(color: Sunset.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotBadge extends StatelessWidget {
  const _SpotBadge({required this.address, required this.onClear});

  final String? address;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 4, 6),
    decoration: BoxDecoration(color: Sunset.mintTint, borderRadius: BorderRadius.circular(16)),
    child: Row(
      children: [
        const Icon(Icons.check_circle_rounded, color: Sunset.mint),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            address == null ? context.l10n.placeLocated : address!,
            style: const TextStyle(color: Sunset.mint, fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          tooltip: context.l10n.noLocation,
          icon: const Icon(Icons.close_rounded, color: Sunset.mint),
          onPressed: onClear,
        ),
      ],
    ),
  );
}

class _Results extends StatelessWidget {
  const _Results({required this.results, required this.trip, required this.onPick});

  final List<PlaceMatch> results;
  final Trip? trip;
  final ValueChanged<PlaceMatch> onPick;

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          context.l10n.placeNoResults,
          style: const TextStyle(color: Sunset.muted),
        ),
      );
    }
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          for (final (i, m) in results.take(6).indexed) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16, color: Sunset.ground),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Sunset.coralTint,
                foregroundColor: Sunset.coralInk,
                child: Icon(Icons.place_rounded),
              ),
              title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: m.address == null ? null : Text(m.address!, maxLines: 2, overflow: TextOverflow.ellipsis),
              contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4),
              // Similar results are told apart by where they are, so look before picking.
              trailing: IconButton(
                tooltip: context.l10n.openInMaps,
                icon: const Icon(Icons.map_rounded, color: Sunset.violet),
                onPressed: () => launchUrl(
                  mapsPlaceUri(
                    name: m.name,
                    address: m.address,
                    city: trip == null ? null : tripCityAt(trip!, m.lat, m.lng),
                  ),
                  mode: LaunchMode.externalApplication,
                ),
              ),
              onTap: () => onPick(m),
            ),
          ],
        ],
      ),
    );
  }
}
