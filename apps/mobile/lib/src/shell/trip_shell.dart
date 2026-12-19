import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../add/add_place_sheet.dart';
import '../add/import_sheet.dart';
import '../share/share_intake.dart';
import '../theme.dart';

/// The trip's tabs: לו״ז, מאגר, the add button, מפה, עוד. In RTL the first tab sits on the right.
class TripShell extends StatelessWidget {
  const TripShell({super.key, required this.tripId, required this.shell});

  final String tripId;
  final StatefulNavigationShell shell;

  void _go(int branch) {
    HapticFeedback.selectionClick();
    // Tapping the current tab again returns it to its first screen.
    shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    lastTripId = tripId;
    return Scaffold(
      body: shell,
      extendBody: true,
      bottomNavigationBar: _NavBar(current: shell.currentIndex, onTab: _go, onAdd: () => _showAddSheet(context)),
    );
  }

  void _showAddSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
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
              Text('מה מוסיפים?', style: Theme.of(sheet).textTheme.headlineMedium),
              const SizedBox(height: 16),
              for (final (icon, label, color, open) in [
                (Icons.link_rounded, 'לינק מטיקטוק, אינסטגרם או כתבה', Sunset.sun, showImportSheet),
                (Icons.place_rounded, 'מקום למאגר', Sunset.coral, showAddPlaceSheet),
                (Icons.receipt_long_rounded, 'הוצאה', Sunset.violet, (BuildContext c, String id) => c.push('/t/$id/expenses?add=1')),
                (Icons.description_rounded, 'מסמך', Sunset.ink, (BuildContext c, String id) => c.push('/t/$id/documents?add=1')),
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
                    trailing: const Icon(Icons.chevron_left_rounded),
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
              tab(0, Icons.calendar_month_rounded, 'לו״ז'),
              tab(1, Icons.star_rounded, 'מאגר'),
              Expanded(
                child: Transform.translate(
                  offset: const Offset(0, -22),
                  child: Center(
                    child: Semantics(
                      button: true,
                      label: 'הוספה',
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
              tab(2, Icons.place_rounded, 'מפה'),
              tab(3, Icons.menu_rounded, 'עוד'),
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
