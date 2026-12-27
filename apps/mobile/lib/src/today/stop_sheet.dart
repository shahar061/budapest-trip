import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/safety.dart';
import '../l10n.dart';
import '../place/place_sheet.dart';
import '../safety/report_sheet.dart';
import '../theme.dart';
import '../travelers/added_by.dart';
import '../widgets/category.dart';
import 'day_edit.dart';
import 'today_screen.dart' show formatDuration;

String partName(AppLocalizations l10n, DayPart part) => switch (part) {
  DayPart.morning => l10n.partMorning,
  DayPart.noon => l10n.partNoon,
  DayPart.evening => l10n.partEvening,
};

String partHours(AppLocalizations l10n, DayPart part) => switch (part) {
  DayPart.morning => l10n.partMorningHours,
  DayPart.noon => l10n.partNoonHours,
  DayPart.evening => l10n.partEveningHours,
};

/// What was asked for in the stop sheet. The day's screen carries it out.
sealed class StopEdit {
  const StopEdit();
}

class RemoveStop extends StopEdit {
  const RemoveStop();
}

class ChangeStop extends StopEdit {
  const ChangeStop(this.item, this.part);

  /// The stop with its new day, time and length.
  final ItineraryItem item;
  final DayPart part;
}

/// Opens a stop's when: its part of the day, time, length and day, or taking it off the day.
Future<StopEdit?> showStopSheet(
  BuildContext context, {
  required TripData data,
  required ItineraryItem item,
  required DayPart part,
}) => showModalBottomSheet<StopEdit>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  // Over the bottom bar, not under it.
  useRootNavigator: true,
  backgroundColor: Sunset.ground,
  builder: (_) => StopSheet(data: data, item: item, part: part),
);

class StopSheet extends ConsumerStatefulWidget {
  const StopSheet({super.key, required this.data, required this.item, required this.part});

  final TripData data;
  final ItineraryItem item;
  final DayPart part;

  @override
  ConsumerState<StopSheet> createState() => _StopSheetState();
}

class _StopSheetState extends ConsumerState<StopSheet> {
  late DayPart _part = widget.part;
  late int? _start = widget.item.startTime == null ? null : minutesOf(widget.item.startTime!);
  late int? _length = widget.item.durationMinutes;
  late DateTime _day = widget.item.day;

  void _setStart(int minutes) => setState(() {
    _start = minutes.clamp(0, 23 * 60 + 59);
    _part = DayPart.at(_start!);
  });

  /// The first tap on + or − only sets a time; the next ones move it.
  void _step(int by) => _setStart(_start == null ? _part.usual : (_start! + by).clamp(0, lastStart));

  Future<void> _pickTime() async {
    final from = _start ?? _part.usual;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: from ~/ 60, minute: from % 60),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (t != null && mounted) _setStart(t.hour * 60 + t.minute);
  }

  void _pickPart(DayPart part) => setState(() {
    // A time from another part doesn't hold any more.
    if (_start != null && part != _part) _start = part.usual;
    _part = part;
  });

  void _save() => Navigator.pop(
    context,
    ChangeStop(
      widget.item.copyWith(
        day: _day,
        startTime: () => _start == null ? null : hhmmOf(_start!),
        durationMinutes: () => _length,
      ),
      _part,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final placeId = widget.item.placeId;
    final lengths = {30, 60, 90, 120, 180, ?widget.item.durationMinutes}.toList()..sort();
    Widget label(String s) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(s, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.data.itemTitle(widget.item), style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.2)),
          if (placeId != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: Sunset.coralInk, padding: EdgeInsets.zero),
                onPressed: () => showPlaceSheet(context, tripId: widget.data.trip.id, placeId: placeId),
                child: Text(l10n.stopDetails),
              ),
            ),
          AddedByLine(
            tripId: widget.data.trip.id,
            userId: widget.item.addedBy,
            at: widget.item.addedAt,
            padding: const EdgeInsets.only(top: 10),
          ),
          label(l10n.stopPart),
          Row(
            children: [
              for (final p in DayPart.values) ...[
                if (p.index > 0) const SizedBox(width: 8),
                Expanded(child: _Choice(label: partName(l10n, p), selected: _part == p, onTap: () => _pickPart(p))),
              ],
            ],
          ),
          label(l10n.stopTime),
          Row(
            children: [
              Expanded(
                child: _Choice(label: l10n.stopNoTime, selected: _start == null, onTap: () => setState(() => _start = null)),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  // Earlier on the left, as on a clock's scale.
                  child: Row(
                    textDirection: TextDirection.ltr,
                    children: [
                      _Step(icon: Icons.remove_rounded, label: l10n.stopEarlier, onTap: () => _step(-15)),
                      Expanded(
                        child: InkWell(
                          onTap: _pickTime,
                          child: SizedBox(
                            height: 48,
                            child: Center(
                              child: _start == null
                                  ? Text(l10n.stopSetTime, style: const TextStyle(fontWeight: FontWeight.w600))
                                  : Text(hhmmOf(_start!), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ),
                      ),
                      _Step(icon: Icons.add_rounded, label: l10n.stopLater, onTap: () => _step(15)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          label(l10n.stopLength),
          _ChipRow(
            selected: _length == null ? null : lengths.indexOf(_length!),
            labels: [for (final m in lengths) formatDuration(context.l10n, m)],
            // Tapping the picked one again clears it.
            onTap: (i) => setState(() => _length = _length == lengths[i] ? null : lengths[i]),
          ),
          label(l10n.stopDay),
          _ChipRow(
            selected: widget.data.trip.days.indexWhere((d) => sameDay(d, _day)),
            labels: [
              for (final (i, d) in widget.data.trip.days.indexed) l10n.noteDayChip(i + 1, DateFormat('d.M').format(d)),
            ],
            onTap: (i) => setState(() => _day = widget.data.trip.days[i]),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(context, const RemoveStop()),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Sunset.coralInk,
                    minimumSize: const Size(0, 52),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(l10n.stopRemove),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: FilledButton(onPressed: _save, child: Text(l10n.stopSave))),
            ],
          ),
          ReportButton(tripId: widget.data.trip.id, kind: ReportKind.plan, itemId: widget.item.id, userId: widget.item.addedBy),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? Sunset.ink : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600, color: selected ? Colors.white : Sunset.ink),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      color: Sunset.coralTint,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(width: 48, height: 48, child: Icon(icon, color: Sunset.coralInk)),
      ),
    ),
  );
}

/// Pills on one line that scrolls sideways, opened with the picked one in view.
class _ChipRow extends StatefulWidget {
  const _ChipRow({required this.labels, required this.selected, required this.onTap});

  final List<String> labels;
  final int? selected;
  final ValueChanged<int> onTap;

  @override
  State<_ChipRow> createState() => _ChipRowState();
}

class _ChipRowState extends State<_ChipRow> {
  final _picked = GlobalKey();
  late final _first = widget.selected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _picked.currentContext;
      if (chip == null) return;
      // Only this row: ensureVisible would also scroll the sheet.
      Scrollable.of(chip, axis: Axis.horizontal).position.ensureVisible(chip.findRenderObject()!, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final (i, l) in widget.labels.indexed)
          Padding(
            key: i == _first ? _picked : null,
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: PillChip(label: l, selected: i == widget.selected, onTap: () => widget.onTap(i)),
          ),
      ],
    ),
  );
}
