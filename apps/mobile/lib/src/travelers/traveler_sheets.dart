import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../l10n/app_localizations.dart';
import '../data/checklist.dart';
import '../data/destinations.dart' show isEmail;
import '../data/expenses.dart';
import '../data/models.dart';
import '../data/money.dart';
import '../data/providers.dart';
import '../theme.dart';
import 'traveler_faces.dart';
import 'travelers_screen.dart' show shortDay;

enum TravelerAction { rename, handOver, remove, report, block }

Future<T?> _sheet<T>(BuildContext context, Widget child) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: Colors.white,
  builder: (c) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(c).bottom),
      child: child,
    ),
  ),
);

const _title = TextStyle(fontSize: 24, height: 1.25, fontWeight: FontWeight.w800);

/// One traveler: their name, a few numbers, and what the viewer may do about them.
Future<TravelerAction?> showTravelerSheet(
  BuildContext context, {
  required String tripId,
  required Member member,
  required int index,
  required bool organizer,
  required String? me,
}) => _sheet(context, _TravelerSheet(tripId: tripId, member: member, index: index, organizer: organizer, me: me));

class _TravelerSheet extends ConsumerWidget {
  const _TravelerSheet({required this.tripId, required this.member, required this.index, required this.organizer, required this.me});

  final String tripId;
  final Member member;
  final int index;
  final bool organizer;
  final String? me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mine = member.userId == me;
    final expenses = ref.watch(expensesProvider(tripId)).value;
    final list = ref.watch(checklistProvider(tripId)).value;
    final home = ref.watch(tripDataProvider(tripId)).value?.trip.homeCurrency;
    final paid = expenses == null || home == null ? null : formatWhole(l10n, sumHome(expenses.where((e) => e.paidBy == member.userId)), home);
    final tasks = list?.items.where((i) => i.assignee == member.userId && !list.isDoneFor(i, member.userId)).length;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    void pick(TravelerAction a) => Navigator.pop(context, a);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TravelerFace(name: member.name, index: index, size: 64),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(member.label(l10n), style: _title),
                  if (member.email case final mail?)
                    Text(
                      mail,
                      textDirection: TextDirection.ltr,
                      textAlign: rtl ? TextAlign.right : TextAlign.left,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, color: Sunset.muted),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            _Fact(member.joinedAt == null ? '–' : shortDay(member.joinedAt!), l10n.travelerSince),
            const SizedBox(width: 8),
            _Fact(paid ?? '–', l10n.travelerPaid),
            const SizedBox(width: 8),
            _Fact(tasks == null ? '–' : '$tasks', l10n.travelerTasks),
          ],
        ),
        const SizedBox(height: 18),
        if (mine || organizer) _ActionRow(Icons.edit_outlined, l10n.travelerRename, onTap: () => pick(TravelerAction.rename)),
        if (organizer && !mine) ...[
          _ActionRow(Icons.star_outline_rounded, l10n.travelerHandOver, onTap: () => pick(TravelerAction.handOver)),
          _ActionRow(Icons.person_remove_outlined, l10n.travelerRemove, danger: true, onTap: () => pick(TravelerAction.remove)),
        ],
        if (organizer && mine) _Note(l10n.travelerOrganizerLeaves),
        if (!mine) ...[
          if (organizer) const Padding(padding: EdgeInsets.only(top: 4, bottom: 12), child: Divider(height: 1, color: Sunset.line)),
          _ActionRow(Icons.flag_outlined, l10n.reportName(member.label(l10n)), onTap: () => pick(TravelerAction.report)),
          _ActionRow(Icons.block_rounded, l10n.blockName(member.label(l10n)), onTap: () => pick(TravelerAction.block)),
        ],
        if (!organizer && !mine) _Note(l10n.travelerOnlyOrganizer),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(color: Sunset.ground, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          FittedBox(child: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: Sunset.muted)),
        ],
      ),
    ),
  );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow(this.icon, this.label, {required this.onTap, this.danger = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      tileColor: danger ? Sunset.coralTint : Sunset.ground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: Icon(icon, color: danger ? Sunset.coralInk : Sunset.violet),
      title: Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: danger ? Sunset.coralInk : Sunset.ink)),
      onTap: onTap,
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Sunset.ground, borderRadius: BorderRadius.circular(16)),
    child: Text(text, style: const TextStyle(fontSize: 14, height: 1.5, color: Sunset.muted)),
  );
}

/// Asks for the name to show on this trip. Returns it, '' for the account's own name, null if closed.
Future<String?> showRenameSheet(BuildContext context, Member member) => _sheet(context, _RenameSheet(member: member));

class _RenameSheet extends StatefulWidget {
  const _RenameSheet({required this.member});

  final Member member;

  @override
  State<_RenameSheet> createState() => _RenameSheetState();
}

class _RenameSheetState extends State<_RenameSheet> {
  late final _name = TextEditingController(text: widget.member.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void save() => Navigator.pop(context, _name.text.trim());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.travelerRenameTitle, style: _title),
        const SizedBox(height: 14),
        TextField(
          controller: _name,
          autofocus: true,
          maxLength: 40,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => save(),
          decoration: InputDecoration(
            counterText: '',
            hintText: widget.member.accountName,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: save,
          style: FilledButton.styleFrom(backgroundColor: Sunset.coralInk),
          child: Text(l10n.travelerSave),
        ),
      ],
    );
  }
}

/// Says what removing does, with the open balance if there is one. True when confirmed.
Future<bool?> showRemoveSheet(BuildContext context, {required String name, required int tasks, required String? balance}) {
  final l10n = AppLocalizations.of(context);
  Widget line(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: Sunset.violet),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.45))),
      ],
    ),
  );
  return _sheet<bool>(
    context,
    Builder(
      builder: (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.travelerRemoveTitle(name), style: _title),
          const SizedBox(height: 16),
          line(Icons.phonelink_erase_rounded, l10n.travelerRemoveAccess(name)),
          line(Icons.inventory_2_outlined, l10n.travelerRemoveKeeps),
          if (tasks > 0) line(Icons.checklist_rounded, l10n.travelerRemoveTasks(tasks)),
          if (balance != null)
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(color: const Color(0xFFFFF0C9), borderRadius: BorderRadius.circular(18)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.travelerOpenBalance, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(l10n.travelerOpenBalanceHint, style: const TextStyle(fontSize: 14, height: 1.45)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(balance, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            style: FilledButton.styleFrom(backgroundColor: Sunset.coralInk),
            child: Text(l10n.travelerRemove),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => Navigator.pop(c, false),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: Sunset.ink,
              side: const BorderSide(color: Sunset.line, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(fontFamily: 'Rubik', fontSize: 16, fontWeight: FontWeight.w700),
            ),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    ),
  );
}

/// Asks for an email and invites it. Returns the invited email, or null if closed.
Future<String?> showInviteSheet(
  BuildContext context, {
  required String tripId,
  required List<Member> members,
  required List<TripInvite> invites,
}) => _sheet(context, _InviteSheet(tripId: tripId, members: members, invites: invites));

class _InviteSheet extends ConsumerStatefulWidget {
  const _InviteSheet({required this.tripId, required this.members, required this.invites});

  final String tripId;
  final List<Member> members;
  final List<TripInvite> invites;

  @override
  ConsumerState<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<_InviteSheet> {
  final _mail = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _mail.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    final l10n = AppLocalizations.of(context);
    final mail = _mail.text.trim().toLowerCase();
    if (_saving) return;
    if (!isEmail(mail)) return setState(() => _error = l10n.travelersBadMail);
    if (widget.members.any((m) => m.active && m.email?.toLowerCase() == mail)) return setState(() => _error = l10n.travelersAlready);
    if (widget.invites.any((i) => i.email == mail && !i.declined)) return Navigator.pop(context, mail);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(tripActionsProvider).invite(widget.tripId, mail);
      if (mounted) Navigator.pop(context, mail);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = switch (e) {
          PostgrestException(:final message) when message.contains('removed by the organizer') => l10n.travelersBlocked,
          PostgrestException(:final message) when message.contains('blocked by you') => l10n.travelersYouBlocked,
          _ => l10n.travelersFailed,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.travelersAdd, style: _title),
        const SizedBox(height: 16),
        TextField(
          controller: _mail,
          autofocus: true,
          autocorrect: false,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.send,
          textDirection: TextDirection.ltr,
          onSubmitted: (_) => _invite(),
          decoration: InputDecoration(
            labelText: l10n.travelersAddMail,
            hintText: 'name@gmail.com',
            hintTextDirection: TextDirection.ltr,
            errorText: _error,
            errorMaxLines: 3,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 10),
        Text('${l10n.travelersAddHint}\n${l10n.travelersAddTell}', style: const TextStyle(fontSize: 13, height: 1.5, color: Sunset.muted)),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _saving ? null : _invite,
          style: FilledButton.styleFrom(backgroundColor: Sunset.coralInk),
          child: _saving ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5)) : Text(l10n.travelersInvite),
        ),
      ],
    );
  }
}
