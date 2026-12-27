import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../data/invitations.dart';
import '../data/providers.dart';
import '../data/safety.dart';
import '../l10n.dart';
import '../safety/report_sheet.dart';
import '../safety/sheet_parts.dart';
import '../theme.dart';
import '../travelers/traveler_faces.dart';
import '../widgets/onward_chevron.dart';

String _facts(BuildContext context, Invitation i) =>
    '\u2066${DateFormat('d.M').format(i.startDate)}–${DateFormat('d.M.yy').format(i.endDate)}\u2069 · ${context.l10n.travelersCount(i.travelers)}';

enum _Answer { join, decline, report }

/// An invitation at the top of the trips list: join, decline, or tap for the details.
class InvitationCard extends ConsumerStatefulWidget {
  const InvitationCard({super.key, required this.invitation});

  final Invitation invitation;

  @override
  ConsumerState<InvitationCard> createState() => _InvitationCardState();
}

class _InvitationCardState extends ConsumerState<InvitationCard> {
  bool _busy = false;

  Invitation get _it => widget.invitation;

  Future<void> _answer(_Answer answer) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    // The card is gone after an answer, but the undo bar still works.
    final container = ProviderScope.containerOf(context, listen: false);
    final actions = container.read(safetyActionsProvider);
    void refresh() => container
      ..invalidate(invitationsProvider)
      ..invalidate(tripsProvider);
    void say(String text, [String? label, VoidCallback? onTap]) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          persist: false,
          content: Text(text),
          action: label == null ? null : SnackBarAction(label: label, textColor: Sunset.sun, onPressed: onTap!),
        ),
      );

    if (answer == _Answer.report) {
      final by = _it.inviterId;
      await showReportSheet(
        context,
        tripId: _it.tripId,
        kind: ReportKind.invite,
        by: by == null ? null : (id: by, name: _it.inviterName ?? _it.inviterEmail ?? '?'),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      if (answer == _Answer.join) {
        await actions.accept(_it.tripId);
        say(l10n.inviteJoined(_it.tripName), l10n.open, () => router.go('/t/${_it.tripId}'));
      } else {
        await actions.decline(_it.tripId);
        say(l10n.inviteDeclined, l10n.undo, () async {
          try {
            await actions.decline(_it.tripId, undo: true);
          } catch (_) {
            say(l10n.travelersFailed);
          }
          refresh();
        });
      }
      HapticFeedback.mediumImpact();
    } catch (_) {
      say(l10n.travelersFailed);
    }
    // Also after a failure: the invitation may have been canceled.
    refresh();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _open() async {
    final answer = await showSafetySheet<_Answer>(context, _InvitationDetails(invitation: _it));
    if (answer != null && mounted) await _answer(answer);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: Sunset.violet, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _busy ? null : _open,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  TravelerFace(name: _it.inviterName, index: 2),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _it.inviterName == null ? l10n.inviteLabel : l10n.inviteFrom(_it.inviterName!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, color: Sunset.muted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _it.tripName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 22, height: 1.2, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(_facts(context, _it), style: const TextStyle(fontSize: 14, color: Sunset.muted)),
                      ],
                    ),
                  ),
                  const OnwardChevron(color: Sunset.muted),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 7,
                    child: MainButton(label: l10n.inviteJoin, busy: _busy, onTap: () => _answer(_Answer.join)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 5,
                    child: PlainButton(label: l10n.inviteDecline, onTap: _busy ? null : () => _answer(_Answer.decline)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvitationDetails extends StatelessWidget {
  const _InvitationDetails({required this.invitation});

  final Invitation invitation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final i = invitation;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    void pick(_Answer a) => Navigator.pop(context, a);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (i.inviterId != null) ...[
          Row(
            children: [
              TravelerFace(name: i.inviterName, index: 2, size: 60),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(i.inviterName ?? l10n.travelerNoName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    if (i.inviterEmail case final mail?)
                      // The whole address: it says who this really is.
                      Text(
                        mail,
                        textDirection: TextDirection.ltr,
                        textAlign: rtl ? TextAlign.right : TextAlign.left,
                        style: const TextStyle(fontSize: 14, color: Sunset.muted),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        Text(l10n.inviteToTrip(i.tripName), style: sheetTitle),
        const SizedBox(height: 6),
        Text(_facts(context, i), style: const TextStyle(fontSize: 15, color: Sunset.muted)),
        const SizedBox(height: 18),
        SheetLine(Icons.event_rounded, l10n.inviteWhatOpens),
        SheetLine(Icons.person_outline_rounded, l10n.inviteWhatTheySee),
        if (i.blockedOnTrip) SheetLine(Icons.block_rounded, l10n.inviteBlockedThere, color: Sunset.coralInk),
        const SizedBox(height: 8),
        MainButton(label: l10n.inviteJoinTrip, onTap: () => pick(_Answer.join)),
        const SizedBox(height: 10),
        PlainButton(label: l10n.inviteDecline, onTap: () => pick(_Answer.decline)),
        const SizedBox(height: 4),
        Center(
          child: TextButton.icon(
            onPressed: () => pick(_Answer.report),
            style: TextButton.styleFrom(foregroundColor: Sunset.coralInk, minimumSize: const Size(48, 44)),
            icon: const Icon(Icons.flag_outlined, size: 20),
            label: Text(l10n.inviteReport, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}

/// A dot on what leads to the trips list, while an invitation waits there.
class InvitationDot extends ConsumerWidget {
  const InvitationDot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(invitationsProvider).value?.isNotEmpty ?? false;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (waiting)
          PositionedDirectional(
            top: -2,
            end: 0,
            child: IgnorePointer(
              child: Semantics(
                label: context.l10n.inviteWaiting,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Sunset.coral,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
