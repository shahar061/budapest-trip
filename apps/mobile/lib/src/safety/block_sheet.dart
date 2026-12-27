import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/expenses.dart';
import '../data/invitations.dart';
import '../data/providers.dart';
import '../data/safety.dart';
import '../l10n.dart';
import '../theme.dart';
import 'sheet_parts.dart';

/// Asks before blocking someone, and what to do on each trip both are on. True once blocked.
Future<bool> showBlockSheet(BuildContext context, {required String userId, required String name}) async =>
    await showSafetySheet<bool>(context, BlockSheet(userId: userId, name: name)) ?? false;

class BlockSheet extends ConsumerStatefulWidget {
  const BlockSheet({super.key, required this.userId, required this.name});

  final String userId;
  final String name;

  @override
  ConsumerState<BlockSheet> createState() => _BlockSheetState();
}

class _BlockSheetState extends ConsumerState<BlockSheet> {
  /// Shared trips to stay on together. The others are parted.
  final _together = <String>{};
  bool _busy = false;
  String? _error;

  Future<void> _block(List<TripInCommon> trips, String? me) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final part = trips.where((t) => !_together.contains(t.id));
    try {
      await ref.read(safetyActionsProvider).block(
        widget.userId,
        remove: [for (final t in part) if (t.organizerId == me) t.id],
        leave: [for (final t in part) if (t.organizerId != me) t.id],
      );
      HapticFeedback.mediumImpact();
      ref
        ..invalidate(tripsProvider)
        ..invalidate(invitationsProvider)
        ..invalidate(blockedPeopleProvider);
      for (final t in part) {
        ref
          ..invalidate(membersProvider(t.id))
          // On a trip the user left, this says so and its screens close.
          ..invalidate(tripDataProvider(t.id));
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = context.l10n.travelersFailed;
        });
        // The trips may have changed meanwhile.
        ref.invalidate(tripsInCommonProvider(widget.userId));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final me = ref.watch(currentUserIdProvider);
    final read = ref.watch(tripsInCommonProvider(widget.userId));
    final trips = read.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.blockTitle(widget.name), style: sheetTitle),
        const SizedBox(height: 14),
        SheetLine(Icons.mail_outline_rounded, l10n.blockInvites),
        SheetLine(Icons.visibility_off_outlined, l10n.blockSilent),
        if (trips != null && trips.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(l10n.blockTrips, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final t in trips)
            _TripChoice(
              trip: t,
              mine: t.organizerId == me,
              name: widget.name,
              together: _together.contains(t.id),
              onChanged: (v) => setState(() => v ? _together.add(t.id) : _together.remove(t.id)),
            ),
        ],
        if (trips == null && !read.hasError) const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator())),
        const SizedBox(height: 10),
        SheetError(_error ?? (trips == null && read.hasError ? l10n.travelersFailed : null)),
        if (trips == null && read.hasError)
          MainButton(label: l10n.tryAgain, onTap: () => ref.invalidate(tripsInCommonProvider(widget.userId)))
        else
          MainButton(label: l10n.block, busy: _busy, onTap: trips == null ? null : () => _block(trips, me)),
        const SizedBox(height: 10),
        PlainButton(label: l10n.cancel, onTap: _busy ? null : () => Navigator.pop(context, false)),
      ],
    );
  }
}

class _TripChoice extends StatelessWidget {
  const _TripChoice({required this.trip, required this.mine, required this.name, required this.together, required this.onChanged});

  final TripInCommon trip;

  /// The user organizes it.
  final bool mine;

  /// Who is being blocked.
  final String name;
  final bool together;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget choice(String label, bool value) => Expanded(
      child: Semantics(
        button: true,
        selected: together == value,
        child: Material(
          color: together == value ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onChanged(value),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      ),
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Sunset.ground, borderRadius: BorderRadius.circular(Sunset.radius)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(trip.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  mine ? l10n.blockTripMine : l10n.blockTripOf(trip.organizerName ?? '?'),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Sunset.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: const Color(0xFFF3E3DC), borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                choice(mine ? l10n.blockRemove(name) : l10n.blockLeave, false),
                const SizedBox(width: 4),
                choice(mine ? l10n.blockKeep : l10n.blockStay, true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
