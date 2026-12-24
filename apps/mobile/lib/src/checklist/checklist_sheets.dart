import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/checklist.dart';
import '../data/checklist_ideas.dart';
import '../data/expenses.dart';
import '../data/models.dart';
import '../theme.dart';
import '../travelers/added_by.dart';
import '../widgets/category.dart';
import 'checklist_screen.dart';

Future<void> _sheet(BuildContext context, Widget child) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  backgroundColor: Sunset.ground,
  builder: (context) => child,
);

Future<void> showChecklistItemSheet(
  BuildContext context, {
  required String tripId,
  required ChecklistKind kind,
  required List<Member> members,
  required int nextSort,
  ChecklistItem? item,
}) => _sheet(context, ChecklistItemSheet(tripId: tripId, kind: kind, members: members, nextSort: nextSort, item: item));

Future<void> showChecklistIdeasSheet(BuildContext context, {required String tripId, required Trip trip, required Checklist list}) =>
    _sheet(context, ChecklistIdeasSheet(tripId: tripId, trip: trip, list: list));

/// The deadlines the form offers, in days before the trip; null: none.
const _dues = <int?>[null, 30, 14, 7, 3, 1, 0];

/// Add or edit a task or a packing item.
class ChecklistItemSheet extends ConsumerStatefulWidget {
  const ChecklistItemSheet({
    super.key,
    required this.tripId,
    required this.kind,
    required this.members,
    required this.nextSort,
    this.item,
  });

  final String tripId;
  final ChecklistKind kind;
  final List<Member> members;
  final int nextSort;
  final ChecklistItem? item;

  @override
  ConsumerState<ChecklistItemSheet> createState() => _ChecklistItemSheetState();
}

class _ChecklistItemSheetState extends ConsumerState<ChecklistItemSheet> {
  ChecklistItem? get _it => widget.item;
  bool get _pack => widget.kind == ChecklistKind.pack;

  late final _title = TextEditingController(text: _it?.title ?? '');
  late final _note = TextEditingController(text: _it?.note ?? '');
  late var _section = _it?.section ?? ChecklistSection.of(widget.kind).first;
  late int? _due = _it?.dueDaysBefore ?? (_pack ? null : 7);
  // A task of someone no longer on the trip is anyone's again.
  late String? _assignee = widget.members.any((m) => m.userId == _it?.assignee) ? _it?.assignee : null;
  late var _perPerson = _it?.perPerson ?? _pack;
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, String failed) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      ref.invalidate(checklistProvider(widget.tripId));
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
    } on Exception catch (_) {
      if (mounted) setState(() => _error = failed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = _pack ? 'מה לארוז?' : 'מה צריך לעשות?');
      return;
    }
    final draft = ChecklistDraft(
      kind: widget.kind,
      section: _section,
      title: title,
      note: _note.text,
      dueDaysBefore: _due,
      assignee: _assignee,
      perPerson: _perPerson,
      auto: _it?.auto,
    );
    final actions = ref.read(checklistActionsProvider);
    _run(
      () => _it == null ? actions.add(widget.tripId, [draft], firstSort: widget.nextSort) : actions.update(_it!.id, draft),
      'לא נשמר. בדקו את החיבור ונסו שוב.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = text.titleSmall?.copyWith(fontWeight: FontWeight.w700);
    final me = ref.watch(meProvider);
    final heading = switch ((_pack, _it == null)) {
      (true, true) => 'פריט חדש לאריזה',
      (true, false) => 'עריכת פריט',
      (false, true) => 'משימה חדשה',
      (false, false) => 'עריכת משימה',
    };

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(heading, style: text.headlineMedium),
            AddedByLine(tripId: widget.tripId, userId: _it?.addedBy, at: _it?.addedAt, padding: const EdgeInsets.only(top: 12)),
            const SizedBox(height: 14),
            TextField(
              controller: _title,
              autofocus: _it == null,
              textInputAction: TextInputAction.done,
              decoration: fieldDecoration(_pack ? 'מה לארוז' : 'מה צריך לעשות'),
            ),
            const SizedBox(height: 18),
            Text(_pack ? 'קבוצה' : 'נושא', style: label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in ChecklistSection.of(widget.kind))
                  PillChip(label: s.label, selected: _section == s, onTap: () => setState(() => _section = s)),
              ],
            ),
            if (!_pack) ...[
              const SizedBox(height: 18),
              Text('עד מתי', style: label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final d in _dues)
                    PillChip(label: d == null ? 'בלי מועד' : dueLabel(d), selected: _due == d, onTap: () => setState(() => _due = d)),
                ],
              ),
              const SizedBox(height: 18),
              Text('מי', style: label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  PillChip(
                    label: 'מישהו מאיתנו',
                    selected: !_perPerson && _assignee == null,
                    onTap: () => setState(() {
                      _perPerson = false;
                      _assignee = null;
                    }),
                  ),
                  for (final m in widget.members)
                    PillChip(
                      label: memberName(widget.members, m.userId, me),
                      selected: !_perPerson && _assignee == m.userId,
                      onTap: () => setState(() {
                        _perPerson = false;
                        _assignee = m.userId;
                      }),
                    ),
                  PillChip(
                    label: 'כל אחד בנפרד',
                    selected: _perPerson,
                    onTap: () => setState(() {
                      _perPerson = true;
                      _assignee = null;
                    }),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            TextField(controller: _note, maxLines: 3, minLines: 1, decoration: fieldDecoration('הערה (לא חובה)')),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: Text(_it == null ? 'הוספה לרשימה' : 'שמירה'),
            ),
            if (_it != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _busy
                    ? null
                    : () => _run(() => ref.read(checklistActionsProvider).delete(_it!.id), 'לא נמחק. בדקו את החיבור ונסו שוב.'),
                style: TextButton.styleFrom(foregroundColor: Sunset.coralInk),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('מחיקה מהרשימה'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The starter list for this trip, less what the checklist already has: everything ticked, so one
/// tap adds it all.
class ChecklistIdeasSheet extends ConsumerStatefulWidget {
  const ChecklistIdeasSheet({super.key, required this.tripId, required this.trip, required this.list});

  final String tripId;
  final Trip trip;
  final Checklist list;

  @override
  ConsumerState<ChecklistIdeasSheet> createState() => _ChecklistIdeasSheetState();
}

class _ChecklistIdeasSheetState extends ConsumerState<ChecklistIdeasSheet> {
  late final _ideas = [
    for (final d in checklistIdeas(widget.trip))
      if (!widget.list.items.any((i) => i.kind == d.kind && i.title.trim() == d.title)) d,
  ];
  late final _picked = {for (var i = 0; i < _ideas.length; i++) i};
  var _busy = false;
  String? _error;

  Future<void> _add() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(checklistActionsProvider).add(
        widget.tripId,
        [for (final (i, d) in _ideas.indexed) if (_picked.contains(i)) d],
        firstSort: widget.list.items.length,
      );
      ref.invalidate(checklistProvider(widget.tripId));
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
    } on Exception catch (_) {
      if (mounted) setState(() => _error = 'לא נוסף. בדקו את החיבור ונסו שוב.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final where = widget.trip.destination ?? widget.trip.name;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('רעיונות לרשימה', style: text.headlineMedium),
          const SizedBox(height: 4),
          Text('לפי $where והתאריכים. אפשר להוריד סימון ממה שלא צריך.', style: const TextStyle(color: Sunset.muted)),
          const SizedBox(height: 12),
          if (_ideas.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('כל הרעיונות כבר ברשימה.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
            )
          else
            for (final kind in ChecklistKind.values)
              if ([for (final (i, d) in _ideas.indexed) if (d.kind == kind) i] case final idx when idx.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 6),
                  child: Text(kind == ChecklistKind.task ? 'משימות' : 'אריזה', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final i in idx)
                        CheckboxListTile(
                          value: _picked.contains(i),
                          onChanged: (on) => setState(() => on == true ? _picked.add(i) : _picked.remove(i)),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: Sunset.mint,
                          title: Text(_ideas[i].title, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            [
                              _ideas[i].section.label,
                              if (_ideas[i].dueDaysBefore case final d?) dueLabel(d),
                              if (_ideas[i].perPerson && kind == ChecklistKind.task) 'כל אחד בנפרד',
                            ].join(' · '),
                            style: const TextStyle(color: Sunset.muted, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 20),
          if (_ideas.isNotEmpty)
            FilledButton(
              onPressed: _busy || _picked.isEmpty ? null : _add,
              child: Text('הוספת ${_picked.length} לרשימה'),
            ),
        ],
      ),
    );
  }
}
