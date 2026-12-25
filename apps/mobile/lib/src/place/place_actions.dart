import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/category.dart';

/// How long the undo bar stays before a delete really happens.
const undoWindow = Duration(seconds: 5);

String dayLabel(AppLocalizations l10n, Trip trip, DateTime day) {
  final i = trip.days.indexWhere((d) => sameDay(d, day));
  return i < 0 ? DateFormat('d.M').format(day) : l10n.noteDayChip(i + 1, DateFormat('d.M').format(day));
}

/// Deletes a place, after asking when it is on the schedule. The place disappears at once and an
/// undo bar shows; the row is removed only when the bar goes away without an undo. [onConfirmed]
/// runs once the user has agreed and before the undo bar shows (the place sheet closes there);
/// nothing after it touches [context] or [ref].
Future<void> deletePlace(
  BuildContext context,
  WidgetRef ref, {
  required String tripId,
  required Place place,
  VoidCallback? onConfirmed,
}) async {
  final data = ref.read(tripDataProvider(tripId)).value;
  final stops = data?.itemsFor(place.id) ?? const <ItineraryItem>[];
  if (stops.isNotEmpty) {
    final days = {for (final s in stops) dayLabel(context.l10n, data!.trip, s.day)}.join(', ');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.l10n.placeDeleteTitle(place.name)),
        content: Text(c.l10n.placeDeleteBody(days)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(context.l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: Sunset.coralInk),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
  }

  HapticFeedback.mediumImpact();
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final hidden = ref.read(hiddenPlacesProvider.notifier);
  final actions = ref.read(tripActionsProvider);
  final container = ProviderScope.containerOf(context, listen: false);
  onConfirmed?.call();
  hidden.hide(place.id);
  messenger.hideCurrentSnackBar();
  final reason = await messenger
      .showSnackBar(
        SnackBar(
          duration: undoWindow,
          // A bar with an action stays until tapped unless told otherwise; this one must time out.
          persist: false,
          content: Text(stops.isEmpty ? l10n.placeDeleted(place.name) : l10n.placeDeletedBoth(place.name)),
          action: SnackBarAction(label: l10n.undo, textColor: Sunset.sun, onPressed: () {}),
        ),
      )
      .closed;
  if (reason == SnackBarClosedReason.action) {
    hidden.show(place.id);
    return;
  }
  try {
    await actions.deletePlace(place.id);
    container.invalidate(tripDataProvider(tripId));
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.placeDeleteFailed(place.name))));
  } finally {
    hidden.show(place.id);
  }
}

/// Asks which day, then adds the place as that day's last stop.
Future<void> addPlaceToDay(BuildContext context, WidgetRef ref, {required String tripId, required Place place}) async {
  final data = ref.read(tripDataProvider(tripId)).value;
  if (data == null) return;
  final day = await showModalBottomSheet<DateTime>(
    context: context,
    // Over the bottom bar, not under it.
    useRootNavigator: true,
    showDragHandle: true,
    backgroundColor: Sunset.ground,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.placeWhichDay, style: Theme.of(c).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in data.trip.days)
                  PillChip(label: dayLabel(context.l10n, data.trip, d), selected: false, onTap: () => Navigator.pop(c, d)),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  if (day == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  try {
    await ref
        .read(tripActionsProvider)
        .addToDay(tripId: tripId, placeId: place.id, day: day, sortOrder: data.nextSortOrder(day));
    ref.invalidate(tripDataProvider(tripId));
    HapticFeedback.mediumImpact();
    messenger.showSnackBar(SnackBar(content: Text(l10n.placeAddedTo(place.name, dayLabel(l10n, data.trip, day)))));
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.homeSaveFailed)));
  }
}

/// Edit a place's name, category and notes.
Future<void> editPlace(BuildContext context, {required String tripId, required Place place}) =>
    showModalBottomSheet<void>(
      context: context,
      // Over the bottom bar, not under it.
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Sunset.ground,
      builder: (_) => _EditSheet(tripId: tripId, place: place),
    );

class _EditSheet extends ConsumerStatefulWidget {
  const _EditSheet({required this.tripId, required this.place});

  final String tripId;
  final Place place;

  @override
  ConsumerState<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends ConsumerState<_EditSheet> {
  late final _name = TextEditingController(text: widget.place.name);
  late final _notes = TextEditingController(text: widget.place.notes);
  late PlaceCategory _category = widget.place.category;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = context.l10n.placeNeedsName);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(tripActionsProvider)
          .updatePlace(widget.place.id, name: name, category: _category, notes: _notes.text);
      ref.invalidate(tripDataProvider(widget.tripId));
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.placeEdit, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            decoration: fieldDecoration(context.l10n.placeName, prefixIcon: const Icon(Icons.place_rounded)),
          ),
          const SizedBox(height: 14),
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
          const SizedBox(height: 14),
          TextField(
            controller: _notes,
            minLines: 2,
            maxLines: 6,
            maxLength: 2000,
            buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
            decoration: fieldDecoration(context.l10n.notesLabel, prefixIcon: const Icon(Icons.notes_rounded)),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? context.l10n.saving : context.l10n.save)),
        ],
      ),
    ),
  );
}
