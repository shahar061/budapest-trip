import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/live_sync.dart';
import '../data/offline_cache.dart';
import '../data/providers.dart';
import '../share/share_intake.dart';
import '../theme.dart';
import '../trips/trip_removal.dart' show tripsChanged;
import '../trips/trips_screen.dart' show launchProvider;

/// The bottom bar's height, without the phone's own inset under it.
const navBarHeight = 68.0;

/// The trip's tabs: הטיול, לו״ז, מאגר, מפה, עוד. In RTL the first tab sits on the right.
class TripShell extends ConsumerWidget {
  const TripShell({super.key, required this.tripId, required this.shell});

  final String tripId;
  final StatefulNavigationShell shell;

  void _go(int branch) {
    HapticFeedback.selectionClick();
    // Tapping the current tab again returns it to its first screen.
    shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    lastTripId = tripId;
    ref.read(launchProvider).pending = false;
    // Partner's changes arrive live while any of the trip's screens is open.
    ref.watch(tripLiveProvider(tripId));
    // Removed from the trip, or the trip was deleted, while it was open: back to the trips list.
    ref.listen(tripDataProvider(tripId), (_, now) {
      if (now.error is! TripGoneException) return;
      final messenger = ScaffoldMessenger.of(context);
      tripsChanged(ProviderScope.containerOf(context, listen: false));
      GoRouter.of(context).go('/');
      messenger.showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).tripGone)));
    });
    final offline = ref.watch(offlineProvider);
    return Scaffold(
      body: Column(
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: offline ? const OfflineBanner() : const SizedBox(width: double.infinity),
          ),
          // The banner already sits under the status bar.
          Expanded(child: MediaQuery.removePadding(context: context, removeTop: offline, child: shell)),
        ],
      ),
      extendBody: true,
      bottomNavigationBar: _NavBar(current: shell.currentIndex, onTab: _go),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.current, required this.onTab});

  final int current;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget tab(int i, IconData icon, String label) => Expanded(
      child: _Tab(icon: icon, label: label, selected: current == i, onTap: () => onTab(i)),
    );

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [BoxShadow(color: Color(0x141B1036), blurRadius: 24, offset: Offset(0, -6))],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: navBarHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              tab(0, Icons.luggage_rounded, l10n.tabHome),
              tab(1, Icons.calendar_month_rounded, l10n.tabToday),
              tab(2, Icons.star_rounded, l10n.tabPool),
              tab(3, Icons.place_rounded, l10n.tabMap),
              tab(4, Icons.menu_rounded, l10n.tabMore),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Sunset.coral : Sunset.muted;
    return Semantics(
      selected: selected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown over the trip while it shows saved data because there is no connection.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: Sunset.ink,
    padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 6, 20, 8),
    child: Row(
      children: [
        const Icon(Icons.cloud_off_rounded, color: Sunset.sun, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            AppLocalizations.of(context).offlineBanner,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
