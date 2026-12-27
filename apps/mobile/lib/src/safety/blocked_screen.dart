import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/invitations.dart';
import '../data/safety.dart';
import '../l10n.dart';
import '../theme.dart';
import '../travelers/traveler_faces.dart';
import '../widgets/async_view.dart';

/// The people the user blocked, from the settings.
class BlockedScreen extends ConsumerWidget {
  const BlockedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    Future<void> unblock(BlockedPerson p) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await ref.read(safetyActionsProvider).unblock(p.userId);
        ref
          ..invalidate(blockedPeopleProvider)
          // An invitation of theirs may have been waiting out of sight.
          ..invalidate(invitationsProvider);
      } catch (_) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.travelersFailed)));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.blockedPeople, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: AsyncView(
        value: ref.watch(blockedPeopleProvider),
        onRetry: () => ref.invalidate(blockedPeopleProvider),
        builder: (people) => people.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(l10n.blockedNone, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.5, color: Sunset.muted)),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  for (final (i, p) in people.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        tileColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Sunset.radius)),
                        leading: TravelerFace(name: p.name, index: i),
                        title: Text(p.name ?? l10n.travelerNoName, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(l10n.blockedSince(DateFormat('d.M').format(p.since.toLocal())), style: const TextStyle(color: Sunset.muted)),
                        trailing: TextButton(
                          onPressed: () => unblock(p),
                          style: TextButton.styleFrom(
                            backgroundColor: Sunset.ground,
                            foregroundColor: Sunset.ink,
                            minimumSize: const Size(48, 44),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text(l10n.unblock, style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
