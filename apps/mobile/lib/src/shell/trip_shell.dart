import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../add/add_place_sheet.dart';
import '../add/import_sheet.dart';
import '../data/live_sync.dart';
import '../data/offline_cache.dart';
import '../share/share_intake.dart';
import '../theme.dart';
import '../trips/trips_screen.dart' show launchProvider;
import '../widgets/onward_chevron.dart';

/// The trip's tabs: הטיול, לו״ז, מאגר, the add button, מפה, עוד. In RTL the first tab sits on the right.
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
      bottomNavigationBar: _NavBar(current: shell.currentIndex, onTab: _go, onAdd: () => _showAddSheet(context)),
    );
  }

  void _showAddSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Sunset.ground,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.addSheetTitle, style: Theme.of(sheet).textTheme.headlineMedium),
              const SizedBox(height: 16),
              for (final (icon, label, color, open) in [
                (Icons.link_rounded, l10n.addLink, Sunset.sun, showImportSheet),
                (Icons.place_rounded, l10n.addPlace, Sunset.coral, showAddPlaceSheet),
                (Icons.receipt_long_rounded, l10n.addExpense, Sunset.violet, (BuildContext c, String id) => c.push('/t/$id/expenses?add=1')),
                (Icons.description_rounded, l10n.addDocument, Sunset.ink, (BuildContext c, String id) => c.push('/t/$id/documents?add=1')),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    tileColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    leading: CircleAvatar(
                      backgroundColor: color,
                      foregroundColor: color == Sunset.sun ? Sunset.ink : Colors.white,
                      child: Icon(icon),
                    ),
                    title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const OnwardChevron(),
                    onTap: () {
                      Navigator.pop(sheet);
                      // The shell's context outlives the sheet; the next sheet or page opens from it.
                      open(context, tripId);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.current, required this.onTab, required this.onAdd});

  final int current;
  final ValueChanged<int> onTab;
  final VoidCallback onAdd;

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
          height: 68,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              tab(0, Icons.luggage_rounded, l10n.tabHome),
              tab(1, Icons.calendar_month_rounded, l10n.tabToday),
              Expanded(
                child: Transform.translate(
                  offset: const Offset(0, -22),
                  child: Center(
                    child: Semantics(
                      button: true,
                      label: l10n.addButton,
                      child: Material(
                        color: Sunset.coral,
                        shape: const CircleBorder(side: BorderSide(color: Colors.white, width: 4)),
                        elevation: 6,
                        shadowColor: Sunset.coral,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onAdd,
                          child: const SizedBox.square(dimension: 64, child: Icon(Icons.add_rounded, color: Colors.white, size: 30)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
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
