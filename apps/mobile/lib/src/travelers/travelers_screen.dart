import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/checklist.dart';
import '../data/expenses.dart';
import '../data/models.dart';
import '../data/money.dart';
import '../data/providers.dart';
import '../data/safety.dart';
import '../safety/block_sheet.dart';
import '../safety/report_sheet.dart';
import '../theme.dart';
import '../trips/trip_removal.dart';
import '../trips/trips_screen.dart' show tripDates;
import '../widgets/async_view.dart';
import '../widgets/onward_chevron.dart';
import 'traveler_faces.dart';
import 'traveler_sheets.dart';

/// נוסעים: who is on the trip, who is invited, and who used to be on it. Everyone can invite; the
/// organizer also removes, brings back, renames and hands the trip over.
class TravelersScreen extends ConsumerStatefulWidget {
  const TravelersScreen({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<TravelersScreen> createState() => _TravelersScreenState();
}

class _TravelersScreenState extends ConsumerState<TravelersScreen> {
  String get _tripId => widget.tripId;

  Future<void> _refresh() async {
    ref.invalidate(tripInvitesProvider(_tripId));
    ref.invalidate(membersProvider(_tripId));
    await ref.read(membersProvider(_tripId).future);
  }

  void _say(String text, {VoidCallback? undo}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: undo == null ? const Duration(seconds: 4) : tripUndoWindow,
          persist: false,
          content: Text(text),
          action: undo == null
              ? null
              : SnackBarAction(label: AppLocalizations.of(context).undo, textColor: Sunset.sun, onPressed: undo),
        ),
      );
  }

  /// Runs a change, reads the list again, and says when it did not work.
  Future<bool> _change(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        _say(isNameRefused(e) ? l10n.nameNotAllowed : l10n.travelersFailed);
      }
      return false;
    }
    HapticFeedback.mediumImpact();
    if (mounted) {
      try {
        await _refresh();
      } catch (_) {
        // The change is saved; the list catches up on the next read.
      }
    }
    return true;
  }

  Future<void> _add(List<Member> all, List<TripInvite> invites) async {
    final l10n = AppLocalizations.of(context);
    final mail = await showInviteSheet(context, tripId: _tripId, members: all, invites: invites);
    if (mail == null || !mounted) return;
    try {
      await _refresh();
    } catch (_) {}
    if (!mounted) return;
    _say(l10n.travelersInviteSaved);
  }

  Future<void> _open(Member m, int index, {required bool organizer, required String? me}) async {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(tripActionsProvider);
    final name = m.label(l10n);
    final picked = await showTravelerSheet(context, tripId: _tripId, member: m, index: index, organizer: organizer, me: me);
    if (picked == null || !mounted) return;
    switch (picked) {
      case TravelerAction.rename:
        final to = await showRenameSheet(context, m);
        if (to != null) await _change(() => actions.renameTraveler(_tripId, m.userId, to));
      case TravelerAction.handOver:
        final ok = await confirmSheet(
          context,
          icon: Icons.star_outline_rounded,
          title: l10n.travelerHandOverTitle(name),
          body: l10n.travelerHandOverBody,
          action: l10n.travelerHandOver,
        );
        if (ok == true && await _change(() => actions.transferTrip(_tripId, m.userId))) {
          // The trip itself names its organizer, for "Delete trip" or "Leave trip".
          ref.invalidate(tripDataProvider(_tripId));
          _say(l10n.travelerHandedOver(name));
        }
      case TravelerAction.remove:
        final ok = await showRemoveSheet(context, name: name, tasks: _openTasks(m), balance: _balanceWith(m));
        if (ok == true && await _change(() => actions.removeTraveler(_tripId, m.userId))) {
          _say(
            l10n.travelerRemoved(name),
            undo: () => _change(() => actions.restoreTraveler(_tripId, m.userId)),
          );
        }
      case TravelerAction.report:
        if (await showReportSheet(context, tripId: _tripId, kind: ReportKind.person, itemId: m.userId, by: (id: m.userId, name: name))) {
          _say(l10n.blockDone(name));
        }
      case TravelerAction.block:
        if (await showBlockSheet(context, userId: m.userId, name: name)) _say(l10n.blockDone(name));
    }
  }

  /// Brings a former traveler back. Unless they were removed just now, that sends an invitation.
  Future<void> _bringBack(Member m) async {
    if (!await _change(() => ref.read(tripActionsProvider).restoreTraveler(_tripId, m.userId)) || !mounted) return;
    final back = ref.read(membersProvider(_tripId)).value?.any((o) => o.userId == m.userId && o.active) ?? false;
    final l10n = AppLocalizations.of(context);
    if (!back) _say(l10n.travelersInvitedAgain(m.label(l10n)));
  }

  int _openTasks(Member m) {
    final list = ref.read(checklistProvider(_tripId)).value;
    return list?.items.where((i) => i.assignee == m.userId && !list.isDoneFor(i, m.userId)).length ?? 0;
  }

  /// What is still owed between the two, as text. Only a trip of two has one clear balance.
  String? _balanceWith(Member m) {
    final all = ref.read(membersProvider(_tripId)).value ?? const [];
    final home = ref.read(tripDataProvider(_tripId)).value?.trip.homeCurrency;
    if (all.length != 2 || home == null) return null;
    final owed = settle(ref.read(expensesProvider(_tripId)).value ?? const [], all[0].userId, all[1].userId);
    return owed == null ? null : formatWhole(AppLocalizations.of(context), owed.amount, home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final members = ref.watch(membersProvider(_tripId));
    final invites = ref.watch(tripInvitesProvider(_tripId)).value ?? const <TripInvite>[];
    final trip = ref.watch(tripDataProvider(_tripId)).value?.trip;
    final me = ref.watch(currentUserIdProvider);
    // Loaded with the screen, so a traveler's sheet opens with its numbers.
    ref.watch(expensesProvider(_tripId));
    ref.watch(checklistProvider(_tripId));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.travelers, style: const TextStyle(fontWeight: FontWeight.w800)),
            if (trip != null)
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${trip.name} · '),
                    // The dates stay in left-to-right order inside the Hebrew line.
                    TextSpan(text: '\u2066${tripDates(trip)}\u2069'),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, color: Sunset.muted),
              ),
          ],
        ),
      ),
      bottomNavigationBar: members.value == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: FilledButton.icon(
                onPressed: () => _add(members.value!, invites),
                style: FilledButton.styleFrom(backgroundColor: Sunset.coralInk),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.travelersAdd),
              ),
            ),
      body: AsyncView(
        value: members,
        onRetry: _refresh,
        builder: (all) {
          final organizer = all.any((m) => m.userId == me && m.organizer);
          final active = [for (final (i, m) in all.indexed) if (m.active) (i, m)];
          final former = [for (final (i, m) in all.indexed) if (!m.active) (i, m)];
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              children: [
                _Heading(l10n.travelersOnTrip(active.length)),
                for (final (i, m) in active)
                  _Card(
                    onTap: () => _open(m, i, organizer: organizer, me: me),
                    leading: TravelerFace(name: m.name, index: i),
                    title: m.userId == me ? l10n.travelerMe(m.label(l10n)) : m.label(l10n),
                    subtitle: m.organizer ? l10n.travelerOrganizer : l10n.travelerCompanion,
                    trailing: const OnwardChevron(color: Sunset.muted),
                  ),
                if (invites.isNotEmpty) _Heading(l10n.travelersInvited),
                for (final invite in invites)
                  _Card(
                    color: Colors.transparent,
                    border: const Color(0xFFC9B6D9),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: invite.declined ? const Color(0xFFF6EAE6) : Sunset.violetTint,
                      foregroundColor: invite.declined ? Sunset.muted : Sunset.violet,
                      child: Icon(invite.declined ? Icons.close_rounded : Icons.mail_outline_rounded),
                    ),
                    title: invite.email,
                    titleLtr: true,
                    subtitle: invite.declined ? l10n.travelerInviteDeclined : l10n.travelerInviteWaits,
                    trailing: TextButton(
                      onPressed: () async {
                        if (await _change(() => ref.read(tripActionsProvider).cancelInvite(_tripId, invite.email))) {
                          if (!invite.declined) _say(l10n.travelersInviteCanceled);
                        }
                      },
                      style: TextButton.styleFrom(foregroundColor: Sunset.coralInk, minimumSize: const Size(48, 44)),
                      child: Text(invite.declined ? l10n.remove : l10n.cancel, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                if (organizer && former.isNotEmpty) ...[
                  _Heading(l10n.travelersFormer),
                  for (final (i, m) in former)
                    _Card(
                      color: const Color(0xFFF6EAE6),
                      leading: TravelerFace(name: m.name, index: i),
                      title: m.label(l10n),
                      subtitle: l10n.travelerFormerHint,
                      trailing: m.accountDeleted ? const SizedBox.shrink() : TextButton(
                        onPressed: () => _bringBack(m),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Sunset.ink,
                          minimumSize: const Size(48, 44),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(l10n.travelerBringBack, style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ),
                ],
                // The organizer deletes the trip from עוד, or hands it over first.
                if (!organizer) ...[const SizedBox(height: 14), TripRemovalRow(tripId: _tripId)],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// "19.12", for when someone joined.
String shortDay(DateTime d) => DateFormat('d.M').format(d.toLocal());

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 14, 4, 10),
    child: Semantics(
      header: true,
      child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Sunset.muted)),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
    this.color = Colors.white,
    this.border,
    this.titleLtr = false,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;
  final Color color;
  final Color? border;

  /// An email reads left to right, but still sits at the row's start.
  final bool titleLtr;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sunset.radius),
          side: border == null ? BorderSide.none : BorderSide(color: border!, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: titleLtr ? TextDirection.ltr : null,
                        textAlign: titleLtr && rtl ? TextAlign.right : null,
                        style: TextStyle(fontSize: titleLtr ? 15 : 17, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle, style: const TextStyle(fontSize: 13, color: Sunset.muted)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
