import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/checklist.dart';
import '../data/expenses.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../l10n.dart';
import '../theme.dart';
import '../travelers/added_by.dart';
import '../widgets/async_view.dart';
import 'checklist_sheets.dart';

/// Everything the checklist screen reads, loaded together.
class ChecklistView {
  const ChecklistView({required this.trip, required this.list, required this.members});

  final Trip trip;
  final Checklist list;
  /// Everyone who is or was on the trip, for names.
  final List<Member> members;

  List<Member> get active => [...members.where((m) => m.active)];
}

final checklistViewProvider = FutureProvider.autoDispose.family<ChecklistView, String>((ref, tripId) async {
  final (data, list, members) = await (
    ref.watch(tripDataProvider(tripId).future),
    ref.watch(checklistProvider(tripId).future),
    ref.watch(membersProvider(tripId).future),
  ).wait;
  return ChecklistView(trip: data.trip, list: list, members: members);
});

/// A member's name, or "אני" for the signed-in user.
String memberName(AppLocalizations l10n, List<Member> members, String? userId, String? me) {
  if (userId != null && userId == me) return l10n.me;
  final name = members.where((m) => m.userId == userId).firstOrNull?.name;
  return name == null ? l10n.checkSomeone : name.split(' ').first;
}

/// Who owns the task. Someone no longer on the trip owns nothing: their tasks are anyone's again.
String? ownerOf(List<Member> members, ChecklistItem item) =>
    members.any((m) => m.userId == item.assignee && !m.active) ? null : item.assignee;

String initialOf(List<Member> members, String userId) {
  final name = members.where((m) => m.userId == userId).firstOrNull?.name;
  return name == null ? '?' : name.characters.first;
}

/// "עוד 25 ימים", or what happens when the trip is here.
String countdown(AppLocalizations l10n, Trip trip, DateTime now) {
  final days = daysBetween(now, trip.startDate);
  if (days > 1) return l10n.checkDaysLeft(days);
  if (days == 1) return l10n.checkFlyTomorrow;
  if (days == 0) return l10n.checkFlyToday;
  return l10n.checkStarted;
}

/// לפני הטיול: the trip's shared tasks, by topic, and everyone's own packing.
class ChecklistScreen extends ConsumerStatefulWidget {
  const ChecklistScreen({super.key, required this.tripId, this.now, this.startOnPacking = false});

  final String tripId;

  /// For tests; defaults to the device clock.
  final DateTime? now;
  final bool startOnPacking;

  @override
  ConsumerState<ChecklistScreen> createState() => _ChecklistScreenState();
}

enum _Filter { all, mine, open }

class _ChecklistScreenState extends ConsumerState<ChecklistScreen> {
  late var _kind = widget.startOnPacking ? ChecklistKind.pack : ChecklistKind.task;
  var _filter = _Filter.all;
  String? _packer;

  /// Ticks made on this phone that the server hasn't confirmed yet, so a tap shows at once.
  final _pending = <String, bool>{};

  DateTime get _now => widget.now ?? DateTime.now();

  Checklist _withPending(Checklist c, String? me) {
    if (_pending.isEmpty || me == null) return c;
    final checks = [...c.checks];
    for (final MapEntry(key: id, value: done) in _pending.entries) {
      final item = c.items.where((i) => i.id == id).firstOrNull;
      if (item == null) continue;
      if (done) {
        if (!checks.any((x) => x.itemId == id && x.userId == me)) checks.add(ChecklistCheck(itemId: id, userId: me));
      } else {
        checks.removeWhere((x) => x.itemId == id && (!item.perPerson || x.userId == me));
      }
    }
    return Checklist(items: c.items, checks: checks, hasHotel: c.hasHotel);
  }

  Future<void> _toggle(ChecklistItem item, bool done) async {
    HapticFeedback.selectionClick();
    setState(() => _pending[item.id] = done);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await ref.read(checklistActionsProvider).setDone(widget.tripId, item, done);
      ref.invalidate(checklistProvider(widget.tripId));
      await ref.read(checklistProvider(widget.tripId).future);
    } on Exception catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.checkTickFailed)));
    } finally {
      if (mounted) setState(() => _pending.remove(item.id));
    }
  }

  void _openItem(ChecklistView view, {ChecklistItem? item}) => showChecklistItemSheet(
    context,
    tripId: widget.tripId,
    kind: item?.kind ?? _kind,
    item: item,
    members: view.active,
    nextSort: view.list.items.length,
  );

  void _openIdeas(ChecklistView view) =>
      showChecklistIdeasSheet(context, tripId: widget.tripId, trip: view.trip, list: view.list);

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(checklistViewProvider(widget.tripId));
    final me = ref.watch(meProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.checkTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (view.value case final v?)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: TextButton.icon(
                onPressed: () => _openIdeas(v),
                style: TextButton.styleFrom(backgroundColor: Sunset.violetTint, foregroundColor: Sunset.violet),
                icon: const Icon(Icons.lightbulb_rounded, size: 18),
                label: Text(context.l10n.checkIdeas, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
        ],
      ),
      floatingActionButton: view.value == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                HapticFeedback.mediumImpact();
                _openItem(view.value!);
              },
              backgroundColor: Sunset.violet,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(_kind == ChecklistKind.pack ? context.l10n.checkItem : context.l10n.checkTask, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
      body: AsyncView(
        value: view,
        onRetry: () => ref.invalidate(checklistProvider(widget.tripId)),
        builder: (v) {
          final list = _withPending(v.list, me);
          final tasks = list.progressOf(me, ChecklistKind.task);
          final packed = list.progressOf(me, ChecklistKind.pack);
          final total = tasks.total + packed.total;
          final packer = _packer ?? me ?? v.active.firstOrNull?.userId;

          return RefreshIndicator(
            onRefresh: () => ref.refresh(checklistProvider(widget.tripId).future),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
              children: [
                _Hero(
                  title: countdown(context.l10n, v.trip, _now),
                  place: [v.trip.destination ?? v.trip.name, context.l10n.dateRange(dueDate(v.trip.startDate), dueDate(v.trip.endDate))].join(' · '),
                  progress: total == 0 ? 0 : (tasks.done + packed.done) / total,
                  line: context.l10n.checkProgress(tasks.done, tasks.total, packed.done, packed.total),
                ),
                const SizedBox(height: 12),
                _Tabs(
                  kind: _kind,
                  taskLabel: tasks.total == 0 ? context.l10n.checkTasks : context.l10n.checkTasksOf(tasks.done, tasks.total),
                  onPick: (k) => setState(() => _kind = k),
                ),
                const SizedBox(height: 12),
                if (_kind == ChecklistKind.task)
                  ..._taskList(v, list, me)
                else
                  ..._packList(v, list, me, packer),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _taskList(ChecklistView v, Checklist list, String? me) {
    if (list.tasks.isEmpty) {
      return [
        _Empty(
          text: context.l10n.checkNoTasks,
          onIdeas: () => _openIdeas(v),
          onAdd: () => _openItem(v),
        ),
      ];
    }
    bool shown(ChecklistItem i) => switch (_filter) {
      _Filter.all => true,
      _Filter.mine => i.assignee == me || i.perPerson,
      _Filter.open => !list.isDoneFor(i, me),
    };
    final sections = [
      for (final s in ChecklistSection.of(ChecklistKind.task))
        (s, [for (final i in list.tasks) if (i.section == s) i]),
    ].where((e) => e.$2.isNotEmpty);

    return [
      Wrap(
        spacing: 8,
        children: [
          for (final (f, label) in [(_Filter.all, context.l10n.all), (_Filter.mine, context.l10n.checkMine), (_Filter.open, context.l10n.checkOpen)])
            ChoiceChip(
              label: Text(label),
              selected: _filter == f,
              onSelected: (_) => setState(() => _filter = f),
              showCheckmark: false,
              selectedColor: Sunset.ink,
              backgroundColor: Colors.white,
              side: BorderSide(color: _filter == f ? Sunset.ink : Sunset.line),
              shape: const StadiumBorder(),
              labelStyle: TextStyle(fontWeight: FontWeight.w600, color: _filter == f ? Colors.white : Sunset.ink),
            ),
        ],
      ),
      const SizedBox(height: 8),
      for (final (section, items) in sections)
        if (items.where(shown).toList() case final visible when visible.isNotEmpty) ...[
          const SizedBox(height: 10),
          _SectionHeader(
            section: section,
            count: '${items.where((i) => list.isDoneFor(i, me)).length}/${items.length}',
          ),
          const SizedBox(height: 8),
          Material(
            color: Colors.white,
            // Not clipped: the first row's face sits on the card's edge.
            borderRadius: BorderRadius.circular(20),
            child: Column(
              children: [
                for (final (n, item) in visible.indexed) ...[
                  if (n > 0) const Divider(height: 1, thickness: 1, color: Color(0xFFF7E3DC)),
                  AddedByMark(
                    tripId: v.trip.id,
                    userId: item.addedBy,
                    size: 24,
                    // Clear of the circle that says who does the task.
                    end: 52,
                    child: _TaskRow(
                    item: item,
                    corners: BorderRadius.vertical(
                      top: n == 0 ? const Radius.circular(20) : Radius.zero,
                      bottom: n == visible.length - 1 ? const Radius.circular(20) : Radius.zero,
                    ),
                    done: list.isDoneFor(item, me),
                    meta: _meta(v, list, item, me),
                    urgent: _urgent(v.trip, list, item, me),
                    who: item.perPerson
                        ? context.l10n.checkEveryone
                        : ownerOf(v.members, item) == null
                            ? null
                            : initialOf(v.members, item.assignee!),
                    onToggle: (done) => _toggle(item, done),
                    onOpen: () => _openItem(v, item: item),
                  ),
                  ),
                ],
              ],
            ),
          ),
        ],
      if (_filter == _Filter.open && list.tasks.every((i) => list.isDoneFor(i, me)))
        Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Text(context.l10n.checkAllDone, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        ),
    ];
  }

  bool _urgent(Trip trip, Checklist list, ChecklistItem item, String? me) {
    final due = item.dueOn(trip);
    return due != null && !list.isDoneFor(item, me) && daysBetween(_now, due) <= 3;
  }

  String _meta(ChecklistView v, Checklist list, ChecklistItem item, String? me) {
    final done = list.isDoneFor(item, me);
    final due = item.dueOn(v.trip);
    final when = due == null
        ? null
        : daysBetween(_now, due) < 0
            ? context.l10n.checkLate(dueDate(due))
            : context.l10n.checkDue(dueDate(due), dueLabel(context.l10n, item.dueDaysBefore!));
    if (list.isAuto(item)) return context.l10n.checkAuto;
    if (item.perPerson) {
      final n = list.tickedBy(item).length;
      final total = math.max(v.active.length, n);
      return [if (!done) when, context.l10n.checkEachOf(n, total)].nonNulls.join(' · ');
    }
    if (done) return context.l10n.checkDoneBy(memberName(context.l10n, v.members, list.tickedBy(item).first, me));
    final owner = ownerOf(v.members, item) == null ? null : memberName(context.l10n, v.members, item.assignee, me);
    return [when, owner].nonNulls.join(' · ').ifEmpty(context.l10n.checkNoDate);
  }

  List<Widget> _packList(ChecklistView v, Checklist list, String? me, String? packer) {
    if (list.packing.isEmpty) {
      return [
        _Empty(
          text: context.l10n.checkNoPacking,
          onIdeas: () => _openIdeas(v),
          onAdd: () => _openItem(v),
        ),
      ];
    }
    final mine = packer == me;
    return [
      if (v.active.length > 1) ...[
        Row(
          children: [
            for (final (n, m) in v.active.indexed) ...[
              if (n > 0) const SizedBox(width: 10),
              Expanded(
                child: _PackerButton(
                  name: memberName(context.l10n, v.members, m.userId, me),
                  initial: initialOf(v.members, m.userId),
                  color: n.isEven ? Sunset.violet : Sunset.coral,
                  progress: context.l10n.checkPackedOf(list.progressOf(m.userId, ChecklistKind.pack).done, list.packing.length),
                  selected: m.userId == packer,
                  onTap: () => setState(() => _packer = m.userId),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
      ],
      for (final s in ChecklistSection.of(ChecklistKind.pack))
        if ([for (final i in list.packing) if (i.section == s) i] case final items when items.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(s.label(context.l10n), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Sunset.muted)),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - 8) / 2;
              return Wrap(
                spacing: 8,
                runSpacing: 14,
                children: [
                  for (final item in items)
                    SizedBox(
                      width: w,
                      child: AddedByMark(
                        tripId: v.trip.id,
                        userId: item.addedBy,
                        size: 24,
                        child: _PackTile(
                        title: item.title,
                        packed: list.isDoneFor(item, packer),
                        onTap: mine
                            ? () => _toggle(item, !list.isDoneFor(item, me))
                            : () => ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(SnackBar(content: Text(context.l10n.checkOwnOnly))),
                        onLongPress: () => _openItem(v, item: item),
                      ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      const SizedBox(height: 14),
      Text(context.l10n.checkLongPress, textAlign: TextAlign.center, style: const TextStyle(color: Sunset.muted, fontSize: 13)),
    ];
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

class _Hero extends StatelessWidget {
  const _Hero({required this.title, required this.place, required this.progress, required this.line});

  final String title;
  final String place;
  final double progress;
  final String line;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
    decoration: BoxDecoration(color: Sunset.coral, borderRadius: BorderRadius.circular(24)),
    child: Row(
      children: [
        SizedBox.square(
          dimension: 68,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.square(
                dimension: 68,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 7,
                  color: Sunset.sun,
                  backgroundColor: Colors.white.withValues(alpha: 0.28),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${(progress * 100).round()}%', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, height: 1)),
                  Text(context.l10n.checkReady, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, height: 1.1)),
              const SizedBox(height: 3),
              Text(place, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
              Text(line, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.kind, required this.taskLabel, required this.onPick});

  final ChecklistKind kind;
  final String taskLabel;
  final ValueChanged<ChecklistKind> onPick;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Row(
      children: [
        for (final (k, label) in [(ChecklistKind.task, taskLabel), (ChecklistKind.pack, context.l10n.checkPacking)])
          Expanded(
            child: Semantics(
              selected: kind == k,
              button: true,
              child: Material(
                color: kind == k ? Sunset.coral : Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onPick(k);
                  },
                  child: SizedBox(
                    height: 44,
                    child: Center(
                      child: Text(
                        label,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: kind == k ? Colors.white : Sunset.ink),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.section, required this.count});

  final ChecklistSection section;
  final String count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: section.color, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 8),
      Expanded(child: Text(section.label(context.l10n), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
      Text(count, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Sunset.muted)),
    ],
  );
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.item,
    required this.corners,
    required this.done,
    required this.meta,
    required this.urgent,
    required this.who,
    required this.onToggle,
    required this.onOpen,
  });

  final ChecklistItem item;

  /// The card's corners this row touches.
  final BorderRadius corners;
  final bool done;
  final String meta;
  final bool urgent;
  final String? who;
  final ValueChanged<bool> onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: corners,
    onTap: onOpen,
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 14, 4),
      child: Row(
        children: [
          Semantics(
            checked: done,
            label: item.title,
            child: InkResponse(
              onTap: () => onToggle(!done),
              radius: 24,
              child: SizedBox.square(dimension: 48, child: Center(child: _Box(done: done, radius: 9))),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: done ? Sunset.muted : Sunset.ink,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: urgent ? Sunset.coralInk : Sunset.muted),
                  ),
                ],
              ),
            ),
          ),
          if (who != null) ...[
            const SizedBox(width: 8),
            Container(
              constraints: const BoxConstraints(minWidth: 30),
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: item.perPerson ? const Color(0xFFFFF1CC) : Sunset.violetTint,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                who!,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: item.perPerson ? const Color(0xFF7A5200) : Sunset.violet),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _Box extends StatelessWidget {
  const _Box({required this.done, required this.radius});

  final bool done;
  final double radius;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 150),
    width: 26,
    height: 26,
    decoration: BoxDecoration(
      color: done ? Sunset.mint : Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: done ? Sunset.mint : Sunset.line, width: 2),
    ),
    child: done ? const Icon(Icons.check_rounded, size: 18, color: Colors.white) : null,
  );
}

class _PackerButton extends StatelessWidget {
  const _PackerButton({
    required this.name,
    required this.initial,
    required this.color,
    required this.progress,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String initial;
  final Color color;
  final String progress;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: selected ? color : Colors.white, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: color,
                child: Text(initial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(progress, style: const TextStyle(fontSize: 12, color: Sunset.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PackTile extends StatelessWidget {
  const _PackTile({required this.title, required this.packed, required this.onTap, required this.onLongPress});

  final String title;
  final bool packed;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: packed,
    child: Material(
      color: packed ? Sunset.mintTint : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: packed ? Sunset.mint : const Color(0xFFF7E3DC), width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        onLongPress: onLongPress,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(color: packed ? Sunset.mint : Sunset.line, shape: BoxShape.circle),
                  child: const Icon(Icons.check_rounded, size: 15, color: Colors.white),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.25, color: packed ? const Color(0xFF0B6B4A) : Sunset.ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text, required this.onIdeas, required this.onAdd});

  final String text;
  final VoidCallback onIdeas;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Sunset.radius)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.checklist_rounded, size: 40, color: Sunset.violet),
        const SizedBox(height: 10),
        Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.4)),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: onIdeas, icon: const Icon(Icons.lightbulb_rounded), label: Text(context.l10n.checkReadyList)),
        const SizedBox(height: 8),
        TextButton(onPressed: onAdd, child: Text(context.l10n.checkAddOwn)),
      ],
    ),
  );
}
