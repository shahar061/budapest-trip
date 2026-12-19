import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../theme.dart';

/// Everything that is not a main tab: the web app's other sections, trip switching, sign-out.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const soon = [
      (Icons.hotel_rounded, 'לינה'),
      (Icons.timeline_rounded, 'ציר זמן'),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('עוד', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          _Row(icon: Icons.auto_awesome_rounded, label: 'ייבוא', onTap: () => context.push('/t/$tripId/imports')),
          _Row(icon: Icons.receipt_long_rounded, label: 'הוצאות', onTap: () => context.push('/t/$tripId/expenses')),
          _Row(icon: Icons.description_rounded, label: 'מסמכים', onTap: () => context.push('/t/$tripId/documents')),
          for (final (icon, label) in soon) _Row(icon: icon, label: label, subtitle: 'בקרוב באפליקציה'),
          const SizedBox(height: 16),
          _Row(icon: Icons.swap_horiz_rounded, label: 'החלפת טיול', onTap: () => context.go('/')),
          _Row(icon: Icons.logout_rounded, label: 'התנתקות', onTap: () => ref.read(authServiceProvider).signOut()),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, this.subtitle, this.onTap});

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: Icon(icon, color: Sunset.violet),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitle == null ? null : Text(subtitle!),
      enabled: onTap != null || subtitle != null,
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
