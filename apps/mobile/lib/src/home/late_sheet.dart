import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/documents.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../theme.dart';
import '../widgets/category.dart';
import 'home_cards.dart';
import 'late.dart';
import 'trip_day.dart';

/// "מתעכבים": how much longer, what moves, and what stays at its time.
Future<void> showLateSheet(BuildContext context, {required TripData data, required DayPlan plan, required DateTime day}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  useRootNavigator: true,
  backgroundColor: Sunset.ground,
  builder: (_) => LateSheet(data: data, plan: plan, day: day, messenger: ScaffoldMessenger.of(context)),
);

class LateSheet extends ConsumerStatefulWidget {
  const LateSheet({super.key, required this.data, required this.plan, required this.day, required this.messenger});

  /// The day as it was when the sheet opened, so the clock doesn't change it under the thumb.
  final TripData data;
  final DayPlan plan;
  final DateTime day;

  /// The screen's own, for the undo bar once the sheet is gone.
  final ScaffoldMessengerState messenger;

  @override
  ConsumerState<LateSheet> createState() => _LateSheetState();
}

class _LateSheetState extends ConsumerState<LateSheet> {
  int _minutes = 30;
  bool _busy = false;
  bool _failed = false;

  Future<void> _save(List<StopChange> changes, String said) async {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(tripActionsProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = widget.messenger;
    void refresh() => container.invalidate(tripDataProvider(widget.data.trip.id));
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await actions.retimeStops(changes);
    } catch (_) {
      refresh();
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
      return;
    }
    refresh();
    HapticFeedback.mediumImpact();
    if (mounted) Navigator.pop(context);
    if (!messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(said),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () async {
              try {
                await actions.retimeStops([for (final c in changes) (id: c.id, to: c.from, from: c.to)]);
              } catch (_) {
                if (messenger.mounted) messenger.showSnackBar(SnackBar(content: Text(l10n.homeSaveFailed)));
              }
              refresh();
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final data = widget.data;
    final docs = ref.watch(documentsProvider(data.trip.id));
    final late = docs.hasValue ? DelayPlan(data, widget.plan, widget.day, Duration(minutes: _minutes), docs.requireValue) : null;
    final current = widget.plan.current;
    String span(int m) => m == 60 ? l10n.lateHour : l10n.homeMinutes(m);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.lateTitle, style: text.headlineMedium),
          const SizedBox(height: 6),
          Text(
            current == null ? l10n.lateHowMuch : l10n.lateHowLong(data.itemTitle(current.item)),
            style: const TextStyle(fontSize: 15, color: Sunset.muted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in const [15, 30, 60]) PillChip(label: span(m), selected: m == _minutes, onTap: () => setState(() => _minutes = m)),
            ],
          ),
          const SizedBox(height: 14),
          if (late == null)
            // Without the documents we can't tell what is booked, so nothing may move.
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: docs.hasError ? Text(l10n.lateNoDocs, style: _warning) : const Center(child: CircularProgressIndicator()),
            )
          else ...[
            if (late.moves.isNotEmpty || late.booked != null)
              PlainCard(
                children: [
                  for (final s in late.moves) _row(s, late.newStart(s), l10n.lateWas(_clock(s.start!)), moved: true),
                  if (late.booked case final s?) _row(s, s.start!, l10n.lateBooked, locked: true),
                  for (final s in late.rest)
                    if (isBooked(s.item, docs.requireValue)) _row(s, s.start!, l10n.lateBooked, locked: true) else _row(s, s.start!, l10n.lateSame),
                ],
              ),
            if (_note(l10n, late) case final note?) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: late.tight || late.pastMidnight ? Sunset.coralTint : Sunset.violetTint, borderRadius: BorderRadius.circular(16)),
                child: Text(note, style: late.tight || late.pastMidnight ? _warning : const TextStyle(fontSize: 14, height: 1.4)),
              ),
            ],
          ],
          if (_failed) ...[const SizedBox(height: 12), Text(l10n.homeSaveFailed, style: _warning)],
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _busy || late == null || !late.possible
                ? null
                : () => _save(late.shift, late.moves.isEmpty ? l10n.lateStayed(span(_minutes)) : l10n.lateMoved(span(_minutes))),
            child: Text(late != null && late.moves.isEmpty ? l10n.lateStay(span(_minutes)) : l10n.lateMove(span(_minutes))),
          ),
          if (late != null && late.moves.isNotEmpty) ...[
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: _busy ? null : () => _save(late.skipNext, l10n.lateSkipped(data.itemTitle(late.moves.first.item))),
              child: Text(l10n.lateSkip(data.itemTitle(late.moves.first.item)), textAlign: TextAlign.center),
            ),
          ],
        ],
      ),
    );
  }

  static const _warning = TextStyle(fontSize: 14, height: 1.4, color: Sunset.coralInk, fontWeight: FontWeight.w600);

  static String _clock(DateTime t) => DateFormat('HH:mm').format(t);

  Widget _row(DayStop s, DateTime start, String hint, {bool moved = false, bool locked = false}) => InfoRow(
    leading: SizedBox(
      width: 46,
      child: Text(_clock(start), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: moved ? Sunset.violet : null)),
    ),
    badge: stopBadge(widget.data, s.item),
    title: widget.data.itemTitle(s.item),
    subtitle: hint,
    trailing: !locked ? null : const Icon(Icons.lock_rounded, size: 18, color: Sunset.muted),
  );

  /// What the delay means for the first booked stop.
  String? _note(AppLocalizations l10n, DelayPlan late) {
    if (late.pastMidnight) return l10n.lateMidnight;
    final booked = late.booked;
    if (booked == null) return null;
    final title = widget.data.itemTitle(booked.item);
    if (late.missed) return l10n.lateMissed(title);
    final leave = l10n.lateLeave(title, _clock(late.leaveBy!));
    return late.moves.isEmpty ? leave : '${l10n.lateRoom(late.room!.inMinutes, widget.data.itemTitle(late.moves.last.item))} $leave';
  }
}
