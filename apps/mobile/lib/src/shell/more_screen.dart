import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/offline_cache.dart';
import '../data/providers.dart';
import '../theme.dart';
import '../trips/trip_removal.dart';
import '../trips/trip_switcher.dart';
import '../widgets/account_button.dart';

/// Signs out. The phone's copies of the trips go with the account; waiting expenses stay for its next sign-in.
Future<void> signOut(WidgetRef ref) async {
  final me = userIdOf(ref.read(supabaseProvider));
  if (me != null) await ref.read(offlineCacheProvider).clear(me);
  await ref.read(authServiceProvider).signOut();
}

/// Everything that is not a main tab: the web app's other sections, trip switching, sign-out.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabMore, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: const [Padding(padding: EdgeInsetsDirectional.only(end: 16), child: AccountButton())],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          _Row(icon: Icons.group_rounded, label: l10n.travelers, onTap: () => context.push('/t/$tripId/travelers')),
          _Row(icon: Icons.checklist_rounded, label: l10n.moreChecklist, onTap: () => context.push('/t/$tripId/checklist')),
          _Row(icon: Icons.auto_awesome_rounded, label: l10n.moreImports, onTap: () => context.push('/t/$tripId/imports')),
          _Row(icon: Icons.hotel_rounded, label: l10n.moreStays, onTap: () => context.push('/t/$tripId/stays')),
          _Row(icon: Icons.timeline_rounded, label: l10n.moreTimeline, onTap: () => context.push('/t/$tripId/timeline')),
          _Row(icon: Icons.receipt_long_rounded, label: l10n.moreExpenses, onTap: () => context.push('/t/$tripId/expenses')),
          _Row(icon: Icons.description_rounded, label: l10n.moreDocuments, onTap: () => context.push('/t/$tripId/documents')),
          _Row(icon: Icons.notifications_rounded, label: l10n.moreNotifications, onTap: () => context.push('/t/$tripId/notifications')),
          const SizedBox(height: 16),
          _Row(icon: Icons.settings_rounded, label: l10n.settings, onTap: () => context.push('/settings')),
          _Row(icon: Icons.swap_horiz_rounded, label: l10n.moreSwitchTrip, onTap: () => showTripSwitcher(context, current: tripId)),
          _Row(
            icon: Icons.logout_rounded,
            label: l10n.signOut,
            onTap: () => signOut(ref),
          ),
          const SizedBox(height: 16),
          TripRemovalRow(tripId: tripId),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: Icon(icon, color: Sunset.violet),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      onTap: onTap,
    ),
  );
}

class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key, required this.title, required this.note});

  final String title;
  final String note;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
    ),
    body: Center(
      child: Text(note, style: const TextStyle(color: Sunset.muted, fontSize: 16)),
    ),
  );
}
