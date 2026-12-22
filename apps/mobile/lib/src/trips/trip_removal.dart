import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../notifications/countdown_service.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import 'trips_screen.dart';

/// How long the "deleted" bar offers Undo.
const tripUndoWindow = Duration(seconds: 6);

/// The red row at the bottom of the More tab: "Delete trip" for the trip's creator, "Leave trip"
/// for everyone else. Hidden until the trip is loaded, since only then is it clear which one.
class TripRemovalRow extends ConsumerWidget {
  const TripRemovalRow({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(tripDataProvider(tripId)).value?.trip;
    final me = ref.watch(currentUserIdProvider);
    // A copy saved on the phone before created_by was read: wait for the fresh one.
    if (trip == null || trip.createdBy == null || me == null) return const SizedBox.shrink();
    final creator = trip.createdBy == me;
    final l10n = AppLocalizations.of(context);
    return ListTile(
      tileColor: Sunset.coralTint,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: Icon(creator ? Icons.delete_outline_rounded : Icons.logout_rounded, color: Sunset.coralInk),
      title: Text(creator ? l10n.deleteTrip : l10n.leaveTrip, style: const TextStyle(fontWeight: FontWeight.w700, color: Sunset.coralInk)),
      subtitle: Text(creator ? l10n.deleteTripHint : l10n.leaveTripHint, style: const TextStyle(color: Color(0xFF8A2A3F))),
      onTap: () => creator ? deleteTrip(context, ref, trip) : leaveTrip(context, ref, trip),
    );
  }
}

/// Asks, then moves the trip to "Recently deleted", goes to the trips list and offers Undo there.
Future<void> deleteTrip(BuildContext context, WidgetRef ref, Trip trip) async {
  final l10n = AppLocalizations.of(context);
  final ok = await confirmSheet(
    context,
    icon: Icons.delete_outline_rounded,
    title: l10n.deleteTripTitle(trip.name),
    body: l10n.deleteTripBody,
    action: l10n.deleteTrip,
  );
  if (ok != true || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final actions = ref.read(tripActionsProvider);
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await actions.deleteTrip(trip.id);
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.tripRemoveFailed)));
    return;
  }
  HapticFeedback.mediumImpact();
  tripsChanged(container);
  router.go('/');
  messenger.hideCurrentSnackBar();
  final reason = await messenger
      .showSnackBar(
        SnackBar(
          duration: tripUndoWindow,
          // A bar with an action stays until tapped unless told otherwise; this one must time out.
          persist: false,
          content: Text(l10n.tripDeleted(trip.name)),
          action: SnackBarAction(label: l10n.undo, textColor: Sunset.sun, onPressed: () {}),
        ),
      )
      .closed;
  if (reason != SnackBarClosedReason.action) return;
  try {
    await actions.restoreTrip(trip.id);
    tripsChanged(container);
    router.go('/t/${trip.id}');
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.tripRemoveFailed)));
  }
}

/// Asks, then takes the user out of the trip and goes to the trips list.
Future<void> leaveTrip(BuildContext context, WidgetRef ref, Trip trip) async {
  final l10n = AppLocalizations.of(context);
  final ok = await confirmSheet(
    context,
    icon: Icons.logout_rounded,
    title: l10n.leaveTripTitle(trip.name),
    body: l10n.leaveTripBody,
    action: l10n.leaveTrip,
  );
  if (ok != true || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await ref.read(tripActionsProvider).leaveTrip(trip.id);
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.tripRemoveFailed)));
    return;
  }
  HapticFeedback.mediumImpact();
  tripsChanged(container);
  router.go('/');
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(l10n.tripLeft(trip.name))));
}

/// Fresh lists everywhere, and reminders that no longer count down to a trip that is gone.
void tripsChanged(ProviderContainer container) {
  container.invalidate(tripsProvider);
  container.invalidate(deletedTripsProvider);
  container.read(countdownSyncProvider).soon();
}

/// The confirm sheet: what happens, a red button that does it, and Cancel.
Future<bool?> confirmSheet(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String body,
  required String action,
}) => showModalBottomSheet<bool>(
  context: context,
  useRootNavigator: true,
  // Taller than the default 9/16 of the screen when the words need it.
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: Colors.white,
  builder: (c) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: CircleAvatar(
              radius: 28,
              backgroundColor: Sunset.coralTint,
              foregroundColor: Sunset.coralInk,
              child: Icon(icon, size: 28),
            ),
          ),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Text(body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.5, color: Sunset.muted)),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            style: FilledButton.styleFrom(backgroundColor: Sunset.coralInk),
            child: Text(action),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => Navigator.pop(c, false),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: Sunset.ink,
              side: const BorderSide(color: Sunset.line, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(fontFamily: 'Rubik', fontSize: 16, fontWeight: FontWeight.w700),
            ),
            child: Text(AppLocalizations.of(context).cancel),
          ),
        ],
      ),
    ),
  ),
);

/// "Recently deleted (2)" under the trips list, only while there is something to restore.
class RecentlyDeletedLink extends ConsumerWidget {
  const RecentlyDeletedLink({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(deletedTripsProvider).value?.length ?? 0;
    if (count == 0) return const SizedBox.shrink();
    return Center(
      child: TextButton.icon(
        onPressed: () => context.push('/trash'),
        style: TextButton.styleFrom(minimumSize: const Size(0, 44), foregroundColor: Sunset.muted),
        icon: const Icon(Icons.delete_outline_rounded, size: 20),
        label: Text(
          AppLocalizations.of(context).recentlyDeletedCount(count),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// "Recently deleted": the user's deleted trips, each with the days left and a Restore button.
class TrashScreen extends ConsumerWidget {
  const TrashScreen({super.key, this.now});

  /// The time, for tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final deleted = ref.watch(deletedTripsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.recentlyDeleted, style: const TextStyle(fontWeight: FontWeight.w800))),
      body: AsyncView(
        value: deleted,
        onRetry: () => ref.invalidate(deletedTripsProvider),
        builder: (list) => RefreshIndicator(
          onRefresh: () => ref.refresh(deletedTripsProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            children: [
              Text(l10n.recentlyDeletedIntro, style: const TextStyle(fontSize: 15, height: 1.5, color: Sunset.muted)),
              const SizedBox(height: 16),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(l10n.recentlyDeletedEmpty, textAlign: TextAlign.center, style: const TextStyle(color: Sunset.muted)),
                ),
              for (final d in list)
                Padding(padding: const EdgeInsets.only(bottom: 12), child: _DeletedRow(deleted: d, now: now ?? DateTime.now())),
              const SizedBox(height: 8),
              Text(l10n.recentlyDeletedCreatorOnly, style: const TextStyle(fontSize: 13, height: 1.5, color: Sunset.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeletedRow extends ConsumerStatefulWidget {
  const _DeletedRow({required this.deleted, required this.now});

  final DeletedTrip deleted;
  final DateTime now;

  @override
  ConsumerState<_DeletedRow> createState() => _DeletedRowState();
}

class _DeletedRowState extends ConsumerState<_DeletedRow> {
  bool _busy = false;

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final trip = widget.deleted.trip;
    setState(() => _busy = true);
    try {
      await ref.read(tripActionsProvider).restoreTrip(trip.id);
    } catch (_) {
      if (mounted) setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.tripRemoveFailed)));
      return;
    }
    HapticFeedback.mediumImpact();
    tripsChanged(container);
    router.go('/t/${trip.id}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final d = widget.deleted;
    final left = d.daysLeft(widget.now);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.trip.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(
                  [tripDates(d.trip), if (tripFlags(d.trip).isNotEmpty) tripFlags(d.trip)].join(' · '),
                  style: const TextStyle(fontSize: 14, color: Sunset.muted),
                ),
                const SizedBox(height: 2),
                Text(
                  '${l10n.deletedAgo(d.daysAgo(widget.now))} · ${l10n.daysLeft(left)}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: left <= 5 ? Sunset.coralInk : Sunset.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.tonal(
            onPressed: _busy ? null : _restore,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Sunset.violetTint,
              foregroundColor: Sunset.violet,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: _busy
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.restore, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
