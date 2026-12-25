import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';
import 'models.dart';
import 'offline_cache.dart';
import 'providers.dart';

/// A task to do before leaving, or something to pack.
enum ChecklistKind {
  task,
  pack;

  static ChecklistKind parse(String? s) => s == 'pack' ? pack : task;
}

/// The checklist's groups: five for tasks, four for packing.
enum ChecklistSection {
  documents(ChecklistKind.task, Sunset.violet),
  bookings(ChecklistKind.task, Sunset.coral),
  money(ChecklistKind.task, Sunset.mint),
  home(ChecklistKind.task, Sunset.muted),
  other(ChecklistKind.task, Sunset.sun),
  essentials(ChecklistKind.pack, Sunset.coral),
  clothes(ChecklistKind.pack, Sunset.violet),
  health(ChecklistKind.pack, Sunset.mint),
  gear(ChecklistKind.pack, Sunset.sun);

  const ChecklistSection(this.kind, this.color);
  final ChecklistKind kind;
  final Color color;

  String label(AppLocalizations l10n) => switch (this) {
    documents => l10n.secDocuments,
    bookings => l10n.secBookings,
    money => l10n.secMoney,
    home => l10n.secHome,
    other => l10n.other,
    essentials => l10n.secEssentials,
    clothes => l10n.secClothes,
    health => l10n.secHealth,
    gear => l10n.secGear,
  };

  static ChecklistSection parse(String? s) => values.firstWhere((v) => v.name == s, orElse: () => other);
  static List<ChecklistSection> of(ChecklistKind kind) => [for (final s in values) if (s.kind == kind) s];
}

/// A row of `checklist_items`.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.kind,
    required this.section,
    required this.title,
    this.note,
    this.dueDaysBefore,
    this.assignee,
    this.perPerson = false,
    this.auto,
    this.sortOrder = 0,
    this.addedBy,
    this.addedAt,
  });

  factory ChecklistItem.fromJson(Map<String, dynamic> j) => ChecklistItem(
    id: j['id'] as String,
    kind: ChecklistKind.parse(j['kind'] as String?),
    section: ChecklistSection.parse(j['section'] as String?),
    title: j['title'] as String,
    note: j['note'] as String?,
    dueDaysBefore: j['due_days_before'] as int?,
    assignee: j['assignee'] as String?,
    perPerson: j['per_person'] as bool? ?? false,
    auto: j['auto'] as String?,
    sortOrder: j['sort_order'] as int? ?? 0,
    addedBy: j['created_by'] as String?,
    addedAt: DateTime.tryParse(j['created_at'] as String? ?? ''),
  );

  static const columns = 'id, kind, section, title, note, due_days_before, assignee, per_person, auto, sort_order, created_by, created_at';

  final String id;
  final ChecklistKind kind;
  final ChecklistSection section;
  final String title;
  final String? note;

  /// Days before the trip's first day; null: no deadline.
  final int? dueDaysBefore;

  /// The member who owns the task; null: any of us.
  final String? assignee;

  /// Each member does it for themselves (packing, an eSIM).
  final bool perPerson;

  /// 'stays': done once the trip has a hotel.
  final String? auto;
  final int sortOrder;

  /// Who added it; null when it isn't known.
  final String? addedBy;
  final DateTime? addedAt;

  DateTime? dueOn(Trip trip) => dueDaysBefore == null
      ? null
      : DateTime(trip.startDate.year, trip.startDate.month, trip.startDate.day - dueDaysBefore!);
}

/// A row of `checklist_checks`: one member's tick.
class ChecklistCheck {
  const ChecklistCheck({required this.itemId, required this.userId});

  factory ChecklistCheck.fromJson(Map<String, dynamic> j) =>
      ChecklistCheck(itemId: j['item_id'] as String, userId: j['user_id'] as String);

  static const columns = 'item_id, user_id';

  final String itemId;
  final String userId;
}

/// The trip's list and its ticks, with the rules for what counts as done.
class Checklist {
  const Checklist({required this.items, required this.checks, this.hasHotel = false});

  final List<ChecklistItem> items;
  final List<ChecklistCheck> checks;

  /// The לינה tab has a hotel, which ticks the "hotel" task by itself.
  final bool hasHotel;

  Checklist withHotel(bool hasHotel) => Checklist(items: items, checks: checks, hasHotel: hasHotel);

  List<ChecklistItem> get tasks => [for (final i in items) if (i.kind == ChecklistKind.task) i];
  List<ChecklistItem> get packing => [for (final i in items) if (i.kind == ChecklistKind.pack) i];

  /// Who ticked the item, in the order they did.
  List<String> tickedBy(ChecklistItem item) => [for (final c in checks) if (c.itemId == item.id) c.userId];

  bool isAuto(ChecklistItem item) => item.auto == 'stays' && hasHotel && tickedBy(item).isEmpty;

  /// Done for [user]: their own tick on a per-person item, anyone's on a shared one.
  bool isDoneFor(ChecklistItem item, String? user) {
    final by = tickedBy(item);
    if (item.perPerson) return user != null && by.contains(user);
    return by.isNotEmpty || isAuto(item);
  }

  /// [user]'s share of the checklist: every task, and their own packing.
  ({int done, int total}) progressOf(String? user, ChecklistKind kind) {
    final list = kind == ChecklistKind.task ? tasks : packing;
    return (done: list.where((i) => isDoneFor(i, user)).length, total: list.length);
  }

  /// The open task with the nearest deadline, for the card on לו״ז.
  ChecklistItem? nextUp(String? user) {
    final open = [for (final t in tasks) if (!isDoneFor(t, user)) t];
    if (open.isEmpty) return null;
    open.sort((a, b) => -(a.dueDaysBefore ?? -1).compareTo(b.dueDaysBefore ?? -1));
    return open.first;
  }
}

/// The trip's checklist. Read through the offline cache, so it opens without signal.
final checklistProvider = FutureProvider.autoDispose.family<Checklist, String>((ref, tripId) {
  final db = ref.watch(supabaseProvider);
  return readThrough(
    ref,
    user: userIdOf(db),
    key: 'checklist-$tripId',
    fetch: () async {
      final (items, checks, hotels) = await (
        db.from('checklist_items').select(ChecklistItem.columns).eq('trip_id', tripId).order('sort_order').order('created_at'),
        db.from('checklist_checks').select(ChecklistCheck.columns).eq('trip_id', tripId).order('checked_at'),
        db.from('stays').select('id').eq('trip_id', tripId).eq('kind', 'hotel').limit(1),
      ).wait;
      return {'items': items, 'checks': checks, 'has_hotel': hotels.isNotEmpty};
    },
    parse: (json) {
      final m = json as Map;
      return Checklist(
        items: rowsOf(m['items'], ChecklistItem.fromJson),
        checks: rowsOf(m['checks'], ChecklistCheck.fromJson),
        hasHotel: m['has_hotel'] == true,
      );
    },
  );
});

/// What the item form fills in, and what a starter idea adds.
class ChecklistDraft {
  const ChecklistDraft({
    required this.kind,
    required this.section,
    required this.title,
    this.note,
    this.dueDaysBefore,
    this.assignee,
    this.perPerson = false,
    this.auto,
  });

  final ChecklistKind kind;
  final ChecklistSection section;
  final String title;
  final String? note;
  final int? dueDaysBefore;
  final String? assignee;
  final bool perPerson;
  final String? auto;

  Map<String, dynamic> toRow() => {
    'kind': kind.name,
    'section': section.name,
    'title': title.trim(),
    'note': note == null || note!.trim().isEmpty ? null : note!.trim(),
    'due_days_before': dueDaysBefore,
    'assignee': perPerson ? null : assignee,
    'per_person': perPerson,
    'auto': auto,
  };
}

final checklistActionsProvider = Provider<ChecklistActions>((ref) => ChecklistActions(ref.watch(supabaseProvider)));

/// Writes to the checklist with the user's own client.
class ChecklistActions {
  const ChecklistActions(this._db);

  final SupabaseClient _db;

  Future<void> add(String tripId, List<ChecklistDraft> drafts, {int firstSort = 0}) => _db.from('checklist_items').insert([
    for (final (i, d) in drafts.indexed) {'trip_id': tripId, ...d.toRow(), 'sort_order': firstSort + i},
  ]);

  Future<void> update(String id, ChecklistDraft draft) => _db.from('checklist_items').update(draft.toRow()).eq('id', id);

  /// Its ticks go with it.
  Future<void> delete(String id) => _db.from('checklist_items').delete().eq('id', id);

  /// Ticks the item as the signed-in user, or takes the tick off. Unticking a shared item takes
  /// everyone's tick off, since it is done once for all.
  Future<void> setDone(String tripId, ChecklistItem item, bool done) async {
    final me = _db.auth.currentUser?.id;
    if (me == null) return;
    if (done) {
      await _db.from('checklist_checks').upsert({'item_id': item.id, 'trip_id': tripId, 'user_id': me}, ignoreDuplicates: true);
    } else if (item.perPerson) {
      await _db.from('checklist_checks').delete().eq('item_id', item.id).eq('user_id', me);
    } else {
      await _db.from('checklist_checks').delete().eq('item_id', item.id);
    }
  }
}

/// "שבוע לפני", "יום לפני"…
String dueLabel(AppLocalizations l10n, int days) => switch (days) {
  0 => l10n.dueOnDay,
  7 => l10n.dueWeek,
  14 => l10n.dueTwoWeeks,
  30 => l10n.dueMonth,
  60 => l10n.dueTwoMonths,
  _ => l10n.dueDays(days),
};

String dueDate(DateTime d) => DateFormat('d.M').format(d);

/// Whole days from [from] to [to], by the calendar.
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
