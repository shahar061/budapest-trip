import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/expenses.dart';
import '../data/models.dart';
import '../data/money.dart';
import '../data/providers.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import 'expense_look.dart';
import 'expense_sheet.dart';

/// Everything the expenses screens read, loaded together.
class Ledger {
  const Ledger({required this.data, required this.expenses, required this.members, required this.me});

  final TripData data;
  final List<Expense> expenses;
  /// Everyone who is or was on the trip: a former traveler's expenses keep their name.
  final List<Member> members;

  List<Member> get active => [...members.where((m) => m.active)];

  /// Those on the trip, then former ones.
  List<Member> get activeFirst => [...active, ...members.where((m) => !m.active)];
  final String? me;

  String get home => data.trip.homeCurrency;

  String nameOf(AppLocalizations l10n, String userId) {
    final m = members.where((m) => m.userId == userId).firstOrNull;
    if (m?.displayName case final name? when name.trim().isNotEmpty) return name;
    return userId == me ? l10n.me : m?.name ?? (m?.accountDeleted ?? false ? l10n.travelerDeleted : l10n.expPartner);
  }

  int indexOf(String userId) => members.indexWhere((m) => m.userId == userId).clamp(0, 99);

  /// What the row is linked to: a stop on the schedule or a place in the pool.
  String? linkedName(Expense e) {
    if (e.itineraryItemId case final id?) {
      final item = data.items.where((i) => i.id == id).firstOrNull;
      if (item != null) return data.itemTitle(item);
    }
    return data.place(e.placeId)?.name;
  }
}

final ledgerProvider = FutureProvider.autoDispose.family<Ledger, String>((ref, tripId) async {
  final (data, expenses, members) = await (
    ref.watch(tripDataProvider(tripId).future),
    ref.watch(expensesProvider(tripId).future),
    ref.watch(membersProvider(tripId).future),
  ).wait;
  return Ledger(data: data, expenses: expenses, members: members, me: ref.watch(meProvider));
});

/// Today, moved into the trip's days: where a new expense lands by default.
DateTime defaultExpenseDay(Trip trip, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  if (today.isBefore(trip.startDate)) return trip.startDate;
  if (today.isAfter(trip.endDate)) return trip.endDate;
  return today;
}

/// הוצאות: the running total, a ledger grouped by day (newest first), and who owes whom.
class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key, required this.tripId, this.now, this.openAdd = false});

  final String tripId;

  /// Fixed in tests; the clock otherwise.
  final DateTime? now;

  /// Opens the add form once loaded (from the + sheet).
  final bool openAdd;

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  late bool _openAdd = widget.openAdd;

  String get tripId => widget.tripId;

  void _refresh(WidgetRef ref) {
    ref.invalidate(expensesProvider(tripId));
    ref.invalidate(membersProvider(tripId));
  }

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider(tripId));
    final now = widget.now ?? DateTime.now();
    if (_openAdd && ledger.value != null) {
      _openAdd = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showExpenseSheet(context, tripId: tripId, ledger: ledger.value!, now: now);
      });
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.expTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (ledger.value case final l?)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: TextButton.icon(
                onPressed: () => showSummarySheet(context, tripId, l),
                icon: const Icon(Icons.balance_rounded),
                label: Text(context.l10n.expSummaryButton),
              ),
            ),
        ],
      ),
      floatingActionButton: ledger.value == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                HapticFeedback.mediumImpact();
                showExpenseSheet(context, tripId: tripId, ledger: ledger.value!, now: now);
              },
              backgroundColor: Sunset.coral,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.l10n.expOne, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
      body: AsyncView(
        value: ledger,
        onRetry: () {
          ref.invalidate(tripDataProvider(tripId));
          _refresh(ref);
        },
        builder: (l) => RefreshIndicator(
          onRefresh: () async {
            _refresh(ref);
            await ref.read(ledgerProvider(tripId).future);
          },
          child: _Ledger(ledger: l, now: now, onOpen: (e) => showExpenseSheet(context, tripId: tripId, ledger: l, now: now, expense: e)),
        ),
      ),
    );
  }
}

class _Ledger extends StatelessWidget {
  const _Ledger({required this.ledger, required this.now, required this.onOpen});

  final Ledger ledger;
  final DateTime now;
  final ValueChanged<Expense> onOpen;

  @override
  Widget build(BuildContext context) {
    final byDay = <DateTime, List<Expense>>{};
    for (final e in ledger.expenses) {
      (byDay[e.spentOn] ??= []).add(e);
    }
    final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
    final trip = ledger.data.trip;
    final today = DateTime(now.year, now.month, now.day);
    final dayIndex = trip.days.indexWhere((d) => sameDay(d, today));

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
      children: [
        _TotalCard(
          total: sumHome(ledger.expenses),
          home: ledger.home,
          count: ledger.expenses.length,
          dayText: dayIndex >= 0 ? context.l10n.homeDayOf(dayIndex + 1, trip.days.length) : null,
        ),
        const SizedBox(height: 18),
        if (days.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                const Icon(Icons.receipt_long_rounded, size: 56, color: Sunset.line),
                const SizedBox(height: 10),
                Text(
                  context.l10n.expEmpty,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Sunset.muted, height: 1.5),
                ),
              ],
            ),
          ),
        for (final day in days) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _dayTitle(context.l10n, day, today),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Sunset.muted, fontSize: 13),
                  ),
                ),
                Text(
                  formatWhole(context.l10n, sumHome(byDay[day]!), ledger.home),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: Sunset.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Sunset.radius)),
            child: Column(
              children: [
                for (final (i, e) in (byDay[day]!..sort((a, b) => b.createdAt.compareTo(a.createdAt))).indexed) ...[
                  if (i > 0) const Divider(height: 1, indent: 68, color: Color(0xFFF6E6E0)),
                  _ExpenseRow(expense: e, ledger: ledger, onTap: () => onOpen(e)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
      ],
    );
  }

  static String _dayTitle(AppLocalizations l10n, DateTime day, DateTime today) {
    final date = '${weekdayName(l10n, day)} ${DateFormat('d.M').format(day)}';
    if (sameDay(day, today)) return l10n.expTodayOn(date);
    if (sameDay(day, today.subtract(const Duration(days: 1)))) return l10n.expYesterdayOn(date);
    return date;
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total, required this.home, required this.count, this.dayText});

  final double total;
  final String home;
  final int count;
  final String? dayText;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(26),
      gradient: const LinearGradient(
        colors: [Sunset.coral, Sunset.violet],
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
      ),
      boxShadow: const [BoxShadow(color: Color(0x40FF4D6D), blurRadius: 24, offset: Offset(0, 10))],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.expTotal, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              FittedBox(
                alignment: AlignmentDirectional.centerStart,
                fit: BoxFit.scaleDown,
                child: Text(
                  formatWhole(context.l10n, total, home),
                  style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800, height: 1.1),
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(context.l10n.expCount(count), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            if (dayText != null) Text(dayText!, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ],
        ),
      ],
    ),
  );
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.expense, required this.ledger, required this.onTap});

  final Expense expense;
  final Ledger ledger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final e = expense;
    final sub = [e.category.label(context.l10n), ledger.linkedName(e), if (!e.isShared) context.l10n.expPersonal].nonNulls.join(' · ');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            ExpenseBadge(category: e.category),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.description ?? e.category.label(context.l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  if (e.pending)
                    Row(
                      children: [
                        const Icon(Icons.cloud_upload_outlined, size: 14, color: Sunset.violet),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            context.l10n.expWaiting,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Sunset.violet, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Sunset.muted, fontSize: 12),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            PayerDot(name: ledger.nameOf(context.l10n, e.paidBy), index: ledger.indexOf(e.paidBy)),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatMoney(context.l10n, e.amount, e.currency), style: const TextStyle(fontWeight: FontWeight.w800)),
                if (e.currency != ledger.home && e.rateToHome > 0)
                  Text('≈ ${formatWhole(context.l10n, e.home, ledger.home)}', style: const TextStyle(color: Sunset.muted, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
