import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../data/safety.dart';
import '../safety/report_sheet.dart';
import '../theme.dart';
import '../travelers/added_by.dart';
import '../widgets/category.dart';

/// Opens the sheet for a free-text note on [day], such as "shopping downtown, 10:00–13:00".
/// [start] ("HH:MM") fills in the start time. With [note], edits that note instead.
/// Resolves to true once something was saved or deleted; the trip's data is already refreshed.
Future<bool?> showNoteSheet(
  BuildContext context,
  String tripId, {
  required DateTime day,
  String? start,
  ItineraryItem? note,
}) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  // Above the bottom bar, which would cover the sheet's lower edge.
  useRootNavigator: true,
  backgroundColor: Sunset.ground,
  builder: (context) => NoteSheet(tripId: tripId, day: day, start: start, note: note),
);

int _minutes(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

String _hhmm(int minutes) {
  final m = minutes % 1440;
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

/// Minutes from [start] to [end], or null when [end] isn't after it. An end in the small hours
/// (up to 06:00) belongs to the next day.
int? noteDuration(String start, String end) {
  final d = _minutes(end) - _minutes(start);
  if (d > 0) return d;
  return d < 0 && _minutes(end) <= 6 * 60 ? d + 1440 : null;
}

/// "10:00–13:00", or just the start when there's no end. Kept left to right inside Hebrew text.
String? noteHours(ItineraryItem note) {
  final start = note.startTime;
  final minutes = note.durationMinutes;
  if (start == null) return null;
  return minutes == null ? start : '\u2066$start–${_hhmm(_minutes(start) + minutes)}\u2069';
}

class NoteSheet extends ConsumerStatefulWidget {
  const NoteSheet({super.key, required this.tripId, required this.day, this.start, this.note});

  final String tripId;
  final DateTime day;
  final String? start;
  final ItineraryItem? note;

  @override
  ConsumerState<NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends ConsumerState<NoteSheet> {
  ItineraryItem? get _note => widget.note;

  late final _title = TextEditingController(text: _note?.title ?? '');
  late final _details = TextEditingController(text: _note?.notes ?? '');
  late DateTime _day = _note?.day ?? widget.day;
  late String? _start = _note == null ? widget.start : _note!.startTime;
  late String? _end = switch (_note) {
    ItineraryItem(:final startTime?, :final durationMinutes?) => _hhmm(_minutes(startTime) + durationMinutes),
    _ => null,
  };
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<String?> _pickTime(String initial) async {
    final m = _minutes(initial);
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    return t == null ? null : _hhmm(t.hour * 60 + t.minute);
  }

  Future<void> _pickStart() async {
    final t = await _pickTime(_start ?? '10:00');
    if (t == null || !mounted) return;
    setState(() {
      // The end moves along, so the note keeps its length.
      final length = _start == null || _end == null ? null : noteDuration(_start!, _end!);
      if (length != null) _end = _hhmm(_minutes(t) + length);
      _start = t;
      _error = null;
    });
  }

  Future<void> _pickEnd() async {
    final start = _start;
    if (start == null) return;
    final t = await _pickTime(_end ?? _hhmm(_minutes(start) + 60));
    if (t == null || !mounted) return;
    setState(() {
      _end = t;
      _error = null;
    });
  }

  Future<void> _save(TripData data) async {
    final l10n = AppLocalizations.of(context);
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = l10n.noteNeedsText);
      return;
    }
    final start = _start;
    final end = _end;
    final duration = start == null || end == null ? null : noteDuration(start, end);
    if (start != null && end != null && duration == null) {
      setState(() => _error = l10n.noteBadEnd);
      return;
    }
    final note = _note;
    // A note whose day and start didn't change keeps the place it was given on the schedule.
    final stays = note != null && sameDay(note.day, _day) && note.startTime == start;
    await _run(
      () => ref
          .read(tripActionsProvider)
          .saveNote(
            tripId: widget.tripId,
            id: note?.id,
            title: title,
            day: _day,
            sortOrder: stays ? note.sortOrder : data.sortOrderAt(_day, start, moving: note?.id),
            startTime: start,
            durationMinutes: duration,
            notes: _details.text,
          ),
      l10n.noteFailed,
    );
  }

  Future<void> _delete() =>
      _run(() => ref.read(tripActionsProvider).deleteNote(_note!.id), AppLocalizations.of(context).noteDeleteFailed);

  Future<void> _run(Future<void> Function() write, String failed) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await write();
      ref.invalidate(tripDataProvider(widget.tripId));
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) setState(() => _error = failed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(tripDataProvider(widget.tripId)).value;
    final text = Theme.of(context).textTheme;
    final label = text.titleSmall?.copyWith(fontWeight: FontWeight.w700);
    final days = data?.trip.days ?? const <DateTime>[];
    final dayNumber = days.indexWhere((d) => sameDay(d, _day)) + 1;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_note == null ? l10n.noteNew : l10n.noteEdit, style: text.headlineMedium),
            AddedByLine(tripId: widget.tripId, userId: _note?.addedBy, at: _note?.addedAt, padding: const EdgeInsets.only(top: 12)),
            const SizedBox(height: 14),
            Text(l10n.noteText, style: label),
            const SizedBox(height: 8),
            TextField(
              controller: _title,
              autofocus: _note == null,
              maxLength: 200,
              buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
              textInputAction: TextInputAction.done,
              decoration: fieldDecoration(l10n.noteHint, prefixIcon: const Icon(Icons.sticky_note_2_rounded)),
            ),
            const SizedBox(height: 18),
            Text(l10n.noteDay, style: label),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (i, d) in days.indexed)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: _DayChip(
                        label: l10n.noteDayChip(i + 1, DateFormat('d.M').format(d)),
                        selected: sameDay(d, _day),
                        onTap: () => setState(() => _day = d),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  Expanded(child: Text(l10n.noteWhen, style: label)),
                  if (_start != null)
                    TextButton.icon(
                      onPressed: () => setState(() {
                        _start = null;
                        _end = null;
                        _error = null;
                      }),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: Text(l10n.noteNoTime),
                    ),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(child: _TimeField(label: l10n.noteFrom, value: _start, onTap: _pickStart)),
                const SizedBox(width: 12),
                Expanded(child: _TimeField(label: l10n.noteTo, value: _end, onTap: _start == null ? null : _pickEnd)),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _details,
              minLines: 1,
              maxLines: 4,
              maxLength: 2000,
              buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
              decoration: fieldDecoration(l10n.noteDetails, prefixIcon: const Icon(Icons.notes_rounded)),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                if (_note != null) ...[
                  FilledButton.icon(
                    onPressed: _busy ? null : _delete,
                    style: FilledButton.styleFrom(
                      backgroundColor: Sunset.coralTint,
                      foregroundColor: Sunset.coralInk,
                      minimumSize: const Size(0, 52),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(l10n.noteDelete),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: _busy || data == null ? null : () => _save(data),
                    child: Text(
                      _busy
                          ? l10n.noteSaving
                          : _note == null
                          ? l10n.noteAdd(dayNumber)
                          : l10n.noteSave,
                    ),
                  ),
                ),
              ],
            ),
            if (_note case final note?) ReportButton(tripId: widget.tripId, kind: ReportKind.plan, itemId: note.id, userId: note.addedBy),
          ],
        ),
      ),
    );
  }
}

/// A day to pick. Brings itself into view when it opens selected, since a long trip's days scroll.
class _DayChip extends StatefulWidget {
  const _DayChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_DayChip> createState() => _DayChipState();
}

class _DayChipState extends State<_DayChip> {
  @override
  void initState() {
    super.initState();
    if (!widget.selected) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Only the row of days: ensureVisible would also scroll the sheet.
      final row = Scrollable.of(context, axis: Axis.horizontal);
      row.position.ensureVisible(context.findRenderObject()!, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) => PillChip(label: widget.label, selected: widget.selected, onTap: widget.onTap);
}

class _TimeField extends StatelessWidget {
  const _TimeField({required this.label, required this.value, required this.onTap});

  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    child: Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Column(
              children: [
                Text(label, style: const TextStyle(fontSize: 13, color: Sunset.muted)),
                const SizedBox(height: 2),
                Text(value ?? '--:--', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
