import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../l10n.dart';
import '../theme.dart';

/// The free imports of a trip and of the signed-in person: how many there are and how many are used.
class ImportAllowance {
  const ImportAllowance({required this.tripUsed, required this.tripLimit, required this.personUsed, required this.personLimit});

  final int tripUsed;
  final int tripLimit;
  final int personUsed;
  final int personLimit;

  int get _tripLeft => (tripLimit - tripUsed).clamp(0, tripLimit);
  int get _personLeft => (personLimit - personUsed).clamp(0, personLimit);

  /// Whichever runs out first.
  int get left => _tripLeft < _personLeft ? _tripLeft : _personLeft;

  /// What to say when nothing is left: the trip's imports are gone, or the person's for the year.
  String spentText(AppLocalizations l10n) => _tripLeft == 0 ? l10n.importLimitTrip : l10n.importLimitPerson;

  /// Null when nothing limits this trip.
  static ImportAllowance? fromJson(Map<String, dynamic>? json) => json == null || json['unlimited'] == true
      ? null
      : ImportAllowance(
          tripUsed: json['tripUsed'] as int,
          tripLimit: json['tripLimit'] as int,
          personUsed: json['personUsed'] as int,
          personLimit: json['personLimit'] as int,
        );
}

/// Null on a trip without limits. An error (no signal, an older server) also shows nothing: the
/// server is the one that enforces the limit.
final importAllowanceProvider = FutureProvider.autoDispose.family<ImportAllowance?, String>(
  (ref, tripId) => ref.watch(webApiProvider).importAllowance(tripId),
  retry: (_, _) => null,
);

/// How many free imports are left, or why there are none. Nothing on a trip without limits.
class ImportAllowanceBanner extends ConsumerWidget {
  const ImportAllowanceBanner({super.key, required this.tripId, this.padding = EdgeInsets.zero});

  final String tripId;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(importAllowanceProvider(tripId)).value;
    if (a == null) return const SizedBox.shrink();
    final spent = a.left == 0;
    return Padding(
      padding: padding,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: spent ? Sunset.sunTint : Sunset.violetTint, borderRadius: BorderRadius.circular(18)),
        child: spent
            ? Text(a.spentText(context.l10n), style: const TextStyle(fontWeight: FontWeight.w600, height: 1.4))
            : Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.importLeft(a.left),
                      style: const TextStyle(color: Sunset.violet, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ExcludeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 5,
                      children: [
                        for (var i = 0; i < a.tripLimit; i++)
                          Container(
                            width: 18,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i < a.tripLimit - a.left ? Sunset.violet : Sunset.violet.withValues(alpha: .22),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
