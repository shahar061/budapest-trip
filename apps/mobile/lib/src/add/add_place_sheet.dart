import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/maps_link.dart';
import '../data/models.dart';
import '../data/providers.dart';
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
  PlaceCategory _category = PlaceCategory.food;
  late DateTime? _day = widget.day;

  /// The picked search result or map link point.
  ({double lat, double lng, String? address})? _spot;
  List<PlaceMatch>? _results;
  bool _searching = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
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
      if (mounted) setState(() => _error = '$e');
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

  Future<void> _save(TripData? data) async {
    final name = _name.text.trim();
    if (name.isEmpty || isWebLink(name)) {
      setState(() => _error = 'צריך שם למקום.');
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
      if (mounted) setState(() => _error = 'השמירה נכשלה. בדקו את החיבור ונסו שוב.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(tripDataProvider(widget.tripId)).value;
    final text = Theme.of(context).textTheme;
    final spot = _spot;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('מקום חדש', style: text.headlineMedium),
            const SizedBox(height: 14),
            TextField(
              controller: _name,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              // Renaming a found place (say, to Hebrew) keeps its location; the ✕ drops it.
              onChanged: (_) {
                if (_results != null) setState(() => _results = null);
              },
              decoration: fieldDecoration(
                'שם המקום או קישור מגוגל מפות',
                prefixIcon: const Icon(Icons.place_rounded),
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                      )
                    : IconButton(tooltip: 'חיפוש', icon: const Icon(Icons.search_rounded), onPressed: _search),
              ),
            ),
            if (spot != null) ...[
              const SizedBox(height: 10),
              _SpotBadge(address: spot.address, onClear: () => setState(() => _spot = null)),
            ] else if (_results != null) ...[
              const SizedBox(height: 10),
              _Results(results: _results!, trip: data?.trip, onPick: _pick),
            ],
            const SizedBox(height: 18),
            Text('קטגוריה', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in PlaceCategory.values)
                  PillChip(
                    label: c.label,
                    icon: categoryLook(c).icon,
                    selected: _category == c,
                    onTap: () => setState(() => _category = c),
                  ),
              ],
            ),
            if (data != null) ...[
              const SizedBox(height: 18),
              Text('לשבץ ביום?', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: PillChip(label: 'רק למאגר', selected: _day == null, onTap: () => setState(() => _day = null)),
                    ),
                    for (final (i, d) in data.trip.days.indexed)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: PillChip(
                          label: 'יום ${i + 1} · ${DateFormat('d.M').format(d)}',
                          selected: _day != null && sameDay(_day!, d),
                          onTap: () => setState(() => _day = d),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            TextField(
              controller: _notes,
              minLines: 1,
              maxLines: 3,
              maxLength: 2000,
              buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
              decoration: fieldDecoration('הערות (לא חובה)', prefixIcon: const Icon(Icons.notes_rounded)),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _saving ? null : () => _save(data),
              child: Text(
                _saving
                    ? 'שומרים…'
                    : _day == null
                    ? 'הוספה למאגר'
                    : 'הוספה ליום',
              ),
            ),
          ],
        ),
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
            address == null ? 'המיקום נמצא, יופיע על המפה' : address!,
            style: const TextStyle(color: Sunset.mint, fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          tooltip: 'בלי מיקום',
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
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('לא מצאנו. אפשר לשמור בלי מיקום, או להדביק קישור מגוגל מפות.', style: TextStyle(color: Sunset.muted)),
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
                tooltip: 'פתיחה בגוגל מפות',
                icon: const Icon(Icons.map_rounded, color: Sunset.violet),
                onPressed: () => launchUrl(
                  mapsPlaceUri(name: m.name, address: m.address, city: trip == null ? null : tripCityAt(trip!, m.lat, m.lng)),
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
