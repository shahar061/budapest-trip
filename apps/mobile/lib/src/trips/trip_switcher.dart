import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/onward_chevron.dart';
import 'invitation_card.dart';
import 'trips_screen.dart';

/// Slides up the user's trips over the current one: tap one to switch, or start a new trip.
Future<void> showTripSwitcher(BuildContext context, {required String current}) {
  HapticFeedback.selectionClick();
  return showModalBottomSheet<void>(
    context: context,
    // Over the tab bar, not under it.
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: Sunset.ground,
    builder: (sheet) => TripSwitcher(current: current, outer: context),
  );
}

class TripSwitcher extends ConsumerWidget {
  const TripSwitcher({super.key, required this.current, required this.outer});

  final String current;

  /// The context under the sheet, which outlives it and does the navigating.
  final BuildContext outer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trips = ref.watch(tripsProvider);
    void go(String location, {bool push = false}) {
      Navigator.pop(context);
      push ? outer.push(location) : outer.go(location);
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.l10n.yourTrips, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 22)),
              const SizedBox(height: 14),
              Flexible(
                child: switch (trips) {
                  AsyncData(:final value) => ListView(
                    shrinkWrap: true,
                    children: [
                      for (final t in _ordered(value))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _TripRow(trip: t, selected: t.id == current, onTap: () => t.id == current ? Navigator.pop(context) : go('/t/${t.id}')),
                        ),
                    ],
                  ),
                  AsyncError() => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(context.l10n.tripsLoadFailed, textAlign: TextAlign.center, style: const TextStyle(color: Sunset.muted)),
                  ),
                  _ => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
                },
              ),
              NewTripTile(onTap: () => go('/new', push: true)),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => go('/'),
                style: TextButton.styleFrom(minimumSize: const Size.fromHeight(44), foregroundColor: Sunset.violet),
                child: InvitationDot(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 4),
                    child: Text(context.l10n.allTrips, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Coming and current trips first, soonest first; then past ones, newest first.
  static List<Trip> _ordered(List<Trip> trips) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final coming = trips.where((t) => !t.endDate.isBefore(today)).toList()..sort((a, b) => a.startDate.compareTo(b.startDate));
    final past = trips.where((t) => t.endDate.isBefore(today)).toList()..sort((a, b) => b.startDate.compareTo(a.startDate));
    return [...coming, ...past];
  }
}

class _TripRow extends StatelessWidget {
  const _TripRow({required this.trip, required this.selected, required this.onTap});

  final Trip trip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : Sunset.ink;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? Sunset.violet : Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.name, style: TextStyle(color: fg, fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(
                        [tripDates(trip), if (tripFlags(trip).isNotEmpty) tripFlags(trip), if (selected) context.l10n.tripOpenNow].join(' · '),
                        style: TextStyle(color: selected ? const Color(0xFFEDE3FF) : Sunset.muted, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const CircleAvatar(
                    radius: 16,
                    backgroundColor: Sunset.sun,
                    foregroundColor: Sunset.ink,
                    child: Icon(Icons.check_rounded, size: 20),
                  )
                else
                  const OnwardChevron(color: Sunset.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
