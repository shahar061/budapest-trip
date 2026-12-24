import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/expenses.dart';
import '../data/models.dart';
import '../theme.dart';
import 'traveler_faces.dart';

/// Who added an item, and their place in the joining order, which sets their color. Null when it
/// isn't known, and on a trip only one person was ever on, where it says nothing.
({Member member, int index})? _adder(WidgetRef ref, String tripId, String? userId) {
  if (userId == null) return null;
  // Former travelers are in this list too, so what they added keeps their face.
  final all = ref.watch(membersProvider(tripId)).value ?? const <Member>[];
  final i = all.indexWhere((m) => m.userId == userId);
  return i < 0 || all.length < 2 ? null : (member: all[i], index: i);
}

/// Puts the face of whoever added an item on the top edge of its card, [child].
class AddedByMark extends ConsumerWidget {
  const AddedByMark({super.key, required this.tripId, required this.userId, required this.child, this.size = 28, this.end = 18});

  final String tripId;

  /// Null: not known, so no mark.
  final String? userId;
  final Widget child;
  final double size;

  /// How far the face is from the card's end side.
  final double end;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final by = _adder(ref, tripId, userId);
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        child,
        if (by != null)
          PositionedDirectional(
            top: -10,
            end: end,
            child: IgnorePointer(
              child: Semantics(
                label: AppLocalizations.of(context).addedBy(by.member.name ?? '?'),
                child: TravelerFace(name: by.member.name, index: by.index, size: size, ring: Sunset.ground),
              ),
            ),
          ),
      ],
    );
  }
}

/// "Added by Noa" and the date, for an item's details. Takes no room when it isn't known.
class AddedByLine extends ConsumerWidget {
  const AddedByLine({super.key, required this.tripId, required this.userId, this.at, this.padding = EdgeInsets.zero, this.color = Colors.white});

  final String tripId;
  final String? userId;
  final DateTime? at;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final by = _adder(ref, tripId, userId);
    if (by == null) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            TravelerFace(name: by.member.name, index: by.index, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppLocalizations.of(context).addedBy(by.member.name ?? '?'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            if (at case final at?) Text(DateFormat('d.M').format(at.toLocal()), style: const TextStyle(fontSize: 13, color: Sunset.muted)),
          ],
        ),
      ),
    );
  }
}
