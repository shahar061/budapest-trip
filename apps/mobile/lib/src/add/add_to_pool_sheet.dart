import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/onward_chevron.dart';
import 'add_place_sheet.dart';
import 'import_sheet.dart';

/// "Add to the pool": a new place, or a link to find places in.
void showAddToPoolSheet(BuildContext context, String tripId) {
  HapticFeedback.mediumImpact();
  final l10n = AppLocalizations.of(context);
  showModalBottomSheet<void>(
    context: context,
    // Over the bottom bar, not under it.
    useRootNavigator: true,
    showDragHandle: true,
    backgroundColor: Sunset.ground,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.addToPool, style: Theme.of(sheet).textTheme.headlineMedium),
            const SizedBox(height: 16),
            for (final (icon, label, color, open) in [
              (Icons.place_rounded, l10n.addPlace, Sunset.coral, showAddPlaceSheet),
              (Icons.link_rounded, l10n.addLink, Sunset.sun, showImportSheet),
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
                    // The screen's context outlives this sheet; the next one opens from it.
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
