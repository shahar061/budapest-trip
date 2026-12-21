import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/providers.dart';
import '../shell/more_screen.dart';
import '../theme.dart';

/// A filled 44pt circle with a tooltip, for header actions.
class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.tooltip, required this.color, required this.onPressed, required this.child});

  final String tooltip;
  final Color color;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox.square(dimension: 44, child: Center(child: child)),
      ),
    ),
  );
}

/// The user's initial; opens a sheet with their name, settings and sign-out. Shown on the trips
/// list and on the trip's own screens, so the account is one tap away everywhere.
class AccountButton extends ConsumerWidget {
  const AccountButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(supabaseProvider).auth.currentUser;
    final name = (user?.userMetadata?['full_name'] as String?) ?? user?.email ?? '';
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return RoundButton(
      tooltip: AppLocalizations.of(context).myAccount,
      color: Sunset.violet,
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        // Over the trip's tab bar, not under it.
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
                if (name.isNotEmpty) Text(name, style: Theme.of(sheet).textTheme.titleMedium),
                if (user?.email != null && user!.email != name)
                  Text(
                    user.email!,
                    textDirection: TextDirection.ltr,
                    textAlign: Directionality.of(sheet) == TextDirection.rtl ? TextAlign.right : TextAlign.left,
                    style: const TextStyle(color: Sunset.muted),
                  ),
                const SizedBox(height: 16),
                ListTile(
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  leading: const Icon(Icons.settings_rounded, color: Sunset.violet),
                  title: Text(AppLocalizations.of(sheet).settings, style: const TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(sheet);
                    context.push('/settings');
                  },
                ),
                const SizedBox(height: 10),
                ListTile(
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  leading: const Icon(Icons.logout_rounded, color: Sunset.violet),
                  title: Text(AppLocalizations.of(sheet).signOut, style: const TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(sheet);
                    signOut(ref);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      child: Text(
        initial,
        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
      ),
    );
  }
}
