import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../place/place_actions.dart';
import '../theme.dart';
import '../timeline/note_sheet.dart';
import '../today/day_edit.dart' show partsOf;
import '../today/stop_sheet.dart' show partName;
import '../timeline/timeline_screen.dart' show clock, legBetween;
import '../widgets/category.dart';
import 'add_place_sheet.dart';

/// Free time between two of a day's stops.
class DayGap {
  const DayGap({required this.after, required this.before, required this.start, required this.end});

  final ItineraryItem after;
  final ItineraryItem before;

  /// Minutes since midnight.
  final int start;
  final int end;

  /// What is left of it at [now], from the next quarter hour; null when that is too short.
  DayGap? from(int now) {
    if (now <= start) return this;
    final next = (now / 15).ceil() * 15;
    return end - next < _minGap ? null : DayGap(after: after, before: before, start: next, end: end);
  }
}

/// Shorter breaks aren't worth a button.
const _minGap = 45;

int _minutes(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

/// The free time between two neighboring stops, or null when it is short or unknown: that takes
/// the first one's start and duration and the second one's start.
DayGap? gapBetween(ItineraryItem a, ItineraryItem b) {
  if (a.startTime == null || a.durationMinutes == null || b.startTime == null) return null;
  final start = _minutes(a.startTime!) + a.durationMinutes!;
  final end = _minutes(b.startTime!);
  return end - start < _minGap ? null : DayGap(after: a, before: b, start: start, end: end);
}

/// Opens "add to day N": pick places from the pool, make a new one, or write a note. With a [gap] they go
/// between its two stops, with a [part] into that empty part of the day, else after the day's last one.
Future<void> showAddToDaySheet(BuildContext context, {required String tripId, required DateTime day, DayGap? gap, DayPart? part}) async {
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final result = await showModalBottomSheet<Object>(
    context: context,
    // Over the bottom bar, not under it.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: Sunset.ground,
    builder: (_) => AddToDaySheet(tripId: tripId, day: day, gap: gap, part: part),
  );
  final data = container.read(tripDataProvider(tripId)).value;
  if (data == null) return;
  if (result == _newPlace) {
    if (!context.mounted) return;
    await showAddPlaceSheet(
      context,
      tripId,
      day: day,
      sortOrder: gap != null
          ? _between(gap, 1).single
          : part != null
          ? _inPart(data.itemsOn(day), part, 1).single
          : null,
      startTime: gap == null ? null : clock(gap.start),
      part: part,
    );
  } else if (result == _newNote) {
    if (!context.mounted) return;
    await showNoteSheet(context, tripId, day: day, start: gap != null ? clock(gap.start) : part == null ? null : clock(part.usual));
  } else if (result is List<String>) {
    final to = dayLabel(data.trip, day).split(' · ').first;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        // Above the add button, which stays in reach.
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 84),
        persist: false,
        duration: undoWindow,
        content: Text(result.length == 1 ? 'מקום אחד נוסף ל$to' : '${result.length} מקומות נוספו ל$to'),
        action: SnackBarAction(
          label: 'ביטול',
          textColor: Sunset.sun,
          onPressed: () async {
            try {
              await container.read(tripActionsProvider).removeStops(result);
              container.invalidate(tripDataProvider(tripId));
            } catch (_) {
              messenger.showSnackBar(const SnackBar(content: Text('הביטול נכשל. בדקו את החיבור ונסו שוב.')));
            }
          },
        ),
      ),
    );
  }
}

const _newPlace = 'new';
const _newNote = 'note';

/// [n] sort orders spread evenly between the gap's two stops.
List<double> _between(DayGap gap, int n) {
  final from = gap.after.sortOrder;
  final step = (gap.before.sortOrder - from) / (n + 1);
  return [for (var i = 1; i <= n; i++) from + step * i];
}

/// [n] sort orders for an empty [part]: after the parts before it and ahead of the later ones.
List<double> _inPart(List<ItineraryItem> stops, DayPart part, int n) {
  final parts = partsOf(stops);
  final before = [for (final p in DayPart.values) if (p.index < part.index) ...parts[p]!].lastOrNull?.sortOrder;
  final after = [for (final p in DayPart.values) if (p.index > part.index) ...parts[p]!].firstOrNull?.sortOrder;
  // With nothing earlier they go right before the later ones. Saved orders that don't follow the
  // day are fine: the part itself decides where these show.
  final from = before ?? (after ?? 1000) - 1000.0 * n;
  final step = after != null && after > from ? (after - from) / (n + 1) : 1000.0;
  return [for (var i = 1; i <= n; i++) from + step * i];
}

/// Pops the new stops' ids, or [_newPlace] or [_newNote] when one of those was asked for.
class AddToDaySheet extends ConsumerStatefulWidget {
  const AddToDaySheet({super.key, required this.tripId, required this.day, this.gap, this.part});

  final String tripId;
  final DateTime day;
  final DayGap? gap;
  final DayPart? part;

  @override
  ConsumerState<AddToDaySheet> createState() => _AddToDaySheetState();
}

class _AddToDaySheetState extends ConsumerState<AddToDaySheet> {
  /// In the order they were tapped, which is the order they go on the day.
  final _picked = <String>[];
  String _query = '';
  bool _saving = false;
  String? _error;

  Future<void> _save(TripData data) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final gap = widget.gap;
    final part = widget.part;
    final n = _picked.length;
    final last = data.nextSortOrder(widget.day);
    try {
      final ids = await ref
          .read(tripActionsProvider)
          .addPlacesToDay(
            tripId: widget.tripId,
            placeIds: _picked,
            day: widget.day,
            sortOrders: gap != null
                ? _between(gap, n)
                : part != null
                ? _inPart(data.itemsOn(widget.day), part, n)
                : [for (var i = 0; i < n; i++) last + 1000 * i],
            // Several places can't all start when the gap does.
            startTime: gap != null && n == 1 ? clock(gap.start) : null,
            part: part,
          );
      ref.invalidate(tripDataProvider(widget.tripId));
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context, ids);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'השמירה נכשלה. בדקו את החיבור ונסו שוב.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(tripDataProvider(widget.tripId)).value;
    if (data == null) return const SizedBox(height: 200);
    final hidden = ref.watch(hiddenPlacesProvider);
    final text = Theme.of(context).textTheme;
    final gap = widget.gap;
    final n = _picked.length;

    // The stop these places come after: the walk is measured from it.
    final stops = data.itemsOn(widget.day);
    final from = data.place(gap?.after.placeId ?? stops.lastOrNull?.placeId);
    final q = _query.trim();
    final pool = [
      for (final p in data.places)
        if (!hidden.contains(p.id) && (q.isEmpty || p.name.contains(q) || (p.address?.contains(q) ?? false)))
          (place: p, stops: data.itemsFor(p.id), leg: legBetween(from, p)),
    ];
    // Places not on any day yet come first, and the nearest first among them.
    int rank(({Place place, List<ItineraryItem> stops, ({bool walk, int meters, int minutes})? leg}) e) =>
        (e.stops.isEmpty ? 0 : 1 << 30) + (e.leg?.meters ?? 1 << 29);
    final order = {for (final (i, e) in pool.indexed) e.place.id: i};
    pool.sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : order[a.place.id]!.compareTo(order[b.place.id]!);
    });

    final dayName = dayLabel(data.trip, widget.day).split(' · ');
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.9,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList.list(
                      children: [
                        Text('הוספה ל${dayName.first}', style: text.headlineMedium),
                        const SizedBox(height: 2),
                        Text(
                          [
                            weekdayName(widget.day),
                            dayName.last,
                            gap != null
                                ? 'החל מ־${clock(gap.start)}'
                                : widget.part == null
                                ? 'בסוף היום'
                                : partName(AppLocalizations.of(context), widget.part!),
                          ].join(' · '),
                          style: const TextStyle(color: Sunset.muted),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            for (final (icon, label, choice) in [
                              (Icons.add_location_alt_outlined, 'מקום חדש', _newPlace),
                              (Icons.sticky_note_2_outlined, AppLocalizations.of(context).noteFree, _newNote),
                            ]) ...[
                              if (choice == _newNote) const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Sunset.ink,
                                    minimumSize: const Size.fromHeight(48),
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                  ),
                                  onPressed: _saving ? null : () => Navigator.pop(context, choice),
                                  icon: Icon(icon, color: Sunset.coralInk),
                                  label: Text(label),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text('מהמאגר', style: text.titleMedium),
                        const SizedBox(height: 8),
                        TextField(
                          onChanged: (v) => setState(() => _query = v),
                          decoration: fieldDecoration('חיפוש במאגר', prefixIcon: const Icon(Icons.search_rounded)),
                        ),
                        const SizedBox(height: 10),
                        if (pool.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Text(
                              q.isEmpty ? 'המאגר עוד ריק. אפשר להוסיף מקום חדש.' : 'אין במאגר מקום כזה.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Sunset.muted),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    sliver: SliverList.separated(
                      itemCount: pool.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final (:place, :stops, :leg) = pool[i];
                        final days = {for (final s in stops) dayLabel(data.trip, s.day).split(' · ').first};
                        final on = _picked.contains(place.id);
                        return _PlaceRow(
                          place: place,
                          picked: on,
                          details: [
                            place.category.label,
                            if (days.isNotEmpty)
                              'כבר ב${days.join(', ')}'
                            else if (leg != null)
                              'כ־${leg.minutes} דק׳ ${leg.walk ? 'הליכה' : 'בתחב״צ'}',
                          ].join(' · '),
                          onTap: _saving
                              ? null
                              : () {
                                  HapticFeedback.selectionClick();
                                  setState(() => on ? _picked.remove(place.id) : _picked.add(place.id));
                                },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600),
                        ),
                      ),
                    FilledButton(
                      onPressed: n == 0 || _saving ? null : () => _save(data),
                      child: Text(
                        _saving
                            ? 'שומרים…'
                            : switch (n) {
                                0 => 'בחרו מקומות להוספה',
                                1 => 'הוספת מקום אחד',
                                _ => 'הוספת $n מקומות',
                              },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.place, required this.picked, required this.details, required this.onTap});

  final Place place;
  final bool picked;
  final String details;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final look = categoryLook(place.category);
    return Semantics(
      selected: picked,
      button: true,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: picked ? Sunset.coralInk : Colors.transparent, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: look.bg, borderRadius: BorderRadius.circular(14)),
                  child: Icon(look.icon, color: look.fg, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      Text(details, style: const TextStyle(fontSize: 13, color: Sunset.muted)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  picked ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: picked ? Sunset.coralInk : Sunset.muted,
                  size: 28,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
