import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/expenses.dart';
import '../data/models.dart';
import '../data/money.dart';
import '../data/safety.dart';
import '../l10n.dart';
import '../safety/report_sheet.dart';
import '../theme.dart';
import '../widgets/category.dart';
import 'expense_look.dart';
import 'expenses_screen.dart';

/// Opens the add form, or the edit form when [expense] is given.
Future<void> showExpenseSheet(BuildContext context, {required String tripId, required Ledger ledger, required DateTime now, Expense? expense}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Sunset.ground,
      builder: (context) => ExpenseSheet(tripId: tripId, ledger: ledger, now: now, expense: expense),
    );

/// The local currency, euro and home currency (plus the edited row's, if it is another one).
List<String> currencyChoices(Trip trip, [String? current]) =>
    {trip.localCurrency, 'EUR', trip.homeCurrency, ?current}.toList();

class ExpenseSheet extends ConsumerStatefulWidget {
  const ExpenseSheet({super.key, required this.tripId, required this.ledger, required this.now, this.expense});

  final String tripId;
  final Ledger ledger;
  final DateTime now;
  final Expense? expense;

  @override
  ConsumerState<ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends ConsumerState<ExpenseSheet> {
  late final _amount = TextEditingController(text: widget.expense == null ? '' : _plain(widget.expense!.amount));
  late final _note = TextEditingController(text: widget.expense?.description ?? '');
  late String _currency = widget.expense?.currency ?? widget.ledger.data.trip.localCurrency;
  late ExpenseCategory _category = widget.expense?.category ?? ExpenseCategory.food;
  late String _payer = widget.expense?.paidBy ?? widget.ledger.me ?? widget.ledger.active.firstOrNull?.userId ?? '';
  late DateTime _day = widget.expense?.spentOn ?? defaultExpenseDay(widget.ledger.data.trip, widget.now);
  late bool _shared = widget.expense?.isShared ?? true;
  late String? _itemId = widget.expense?.itineraryItemId;
  bool _busy = false;
  bool _confirmDelete = false;
  String? _error;

  static String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = parseAmount(_amount.text);
    if (amount == null) {
      setState(() => _error = context.l10n.expNeedsAmount);
      return;
    }
    final item = widget.ledger.data.items.where((i) => i.id == _itemId).firstOrNull;
    final input = ExpenseInput(
      amount: amount,
      currency: _currency,
      category: _category,
      paidBy: _payer,
      spentOn: _day,
      isShared: _shared,
      description: _note.text,
      itineraryItemId: item?.id,
      placeId: item?.placeId ?? (item == null ? widget.expense?.placeId : null),
    );
    setState(() {
      _busy = true;
      _error = null;
    });
    final actions = ref.read(expenseActionsProvider);
    final home = widget.ledger.home;
    final l10n = context.l10n;
    try {
      var saved = true;
      if (widget.expense case final before?) {
        await actions.update(before, input, home: home);
      } else {
        saved = await actions.add(widget.tripId, input, home: home);
      }
      ref.invalidate(expensesProvider(widget.tripId));
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      Navigator.pop(context);
      if (!saved) messenger?.showSnackBar(SnackBar(content: Text(l10n.expOffline)));
    } on ExpenseException catch (e) {
      if (mounted) setState(() => _error = e.text(l10n));
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.expSaveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    setState(() => _busy = true);
    try {
      await ref.read(expenseActionsProvider).delete(widget.expense!);
      ref.invalidate(expensesProvider(widget.tripId));
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = context.l10n.expDeleteFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ledger = widget.ledger;
    final trip = ledger.data.trip;
    final days = trip.days.any((d) => sameDay(d, _day)) ? trip.days : ([...trip.days, _day]..sort());
    final dayItems = ledger.data.itemsOn(_day);
    final editing = widget.expense;
    const label = TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Sunset.muted);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(editing == null ? context.l10n.expNew : context.l10n.expEdit, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Sunset.radius)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _amount,
                    autofocus: editing == null,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Sunset.ink),
                    onChanged: (_) => setState(() => _error = null),
                    decoration: InputDecoration(
                      hintText: '0',
                      border: InputBorder.none,
                      suffixText: currencySymbol(_currency),
                      suffixStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Sunset.muted),
                    ),
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      for (final c in currencyChoices(trip, editing?.currency))
                        PillChip(label: '${currencySymbol(c)} $c', selected: _currency == c, onTap: () => setState(() => _currency = c)),
                    ],
                  ),
                  if (editing != null && editing.currency != ledger.home && editing.currency == _currency)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        context.l10n.expRate(editing.currency, NumberFormat('0.####').format(editing.rateToHome), currencySymbol(ledger.home)),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Sunset.muted, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(context.l10n.expWhat, style: label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in ExpenseCategory.values)
                  PillChip(label: c.label(context.l10n), icon: expenseLook(c).icon, selected: _category == c, onTap: () => setState(() => _category = c)),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLength: 200,
              textInputAction: TextInputAction.done,
              decoration: fieldDecoration(context.l10n.expDescription, prefixIcon: const Icon(Icons.edit_note_rounded)).copyWith(counterText: ''),
            ),
            const SizedBox(height: 16),
            if (ledger.members.isNotEmpty) ...[
              Text(context.l10n.expWhoPaid, style: label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in ledger.members.where((m) => m.active || m.userId == _payer))
                    PillChip(label: ledger.nameOf(context.l10n, m.userId), selected: _payer == m.userId, onTap: () => setState(() => _payer = m.userId)),
                ],
              ),
              const SizedBox(height: 16),
            ],
            Text(context.l10n.expWhen, style: label),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final (i, d) in days.indexed)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: PillChip(
                        label: trip.days.contains(d) ? context.l10n.noteDayChip(i + 1, DateFormat('d.M').format(d)) : DateFormat('d.M').format(d),
                        selected: sameDay(d, _day),
                        onTap: () => setState(() {
                          _day = d;
                          _itemId = null;
                        }),
                      ),
                    ),
                ],
              ),
            ),
            if (dayItems.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: dayItems.any((i) => i.id == _itemId) ? _itemId : null,
                isExpanded: true,
                decoration: fieldDecoration('', prefixIcon: const Icon(Icons.link_rounded)),
                items: [
                  DropdownMenuItem(value: null, child: Text(context.l10n.expNoLink)),
                  for (final item in dayItems)
                    DropdownMenuItem(value: item.id, child: Text(ledger.data.itemTitle(item), overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => _itemId = v),
              ),
            ],
            const SizedBox(height: 12),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: SwitchListTile(
                value: _shared,
                onChanged: (v) => setState(() => _shared = v),
                activeThumbColor: Colors.white,
                activeTrackColor: Sunset.violet,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Text(context.l10n.expShared, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(_shared ? context.l10n.expSharedHint : context.l10n.expPersonalHint),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 16),
            FilledButton(onPressed: _busy ? null : _save, child: Text(_busy ? context.l10n.saving : (editing == null ? context.l10n.add : context.l10n.save))),
            if (editing != null) ...[
              const SizedBox(height: 8),
              if (_confirmDelete)
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: Sunset.coralInk),
                        onPressed: _busy ? null : _delete,
                        child: Text(context.l10n.expDeleteYes),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                        onPressed: () => setState(() => _confirmDelete = false),
                        child: Text(context.l10n.cancel),
                      ),
                    ),
                  ],
                )
              else
                TextButton(
                  onPressed: () => setState(() => _confirmDelete = true),
                  style: TextButton.styleFrom(foregroundColor: Sunset.coralInk, minimumSize: const Size.fromHeight(48)),
                  child: Text(context.l10n.expDelete),
                ),
              if (!editing.pending) ReportButton(tripId: widget.tripId, kind: ReportKind.expense, itemId: editing.id, userId: editing.paidBy),
            ],
          ],
        ),
      ),
    );
  }
}

/// Totals by payer and category, who owes whom, and the user's name on the list.
Future<void> showSummarySheet(BuildContext context, String tripId, Ledger ledger) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  backgroundColor: Sunset.ground,
  builder: (context) => SummarySheet(tripId: tripId, ledger: ledger),
);

class SummarySheet extends ConsumerStatefulWidget {
  const SummarySheet({super.key, required this.tripId, required this.ledger});

  final String tripId;
  final Ledger ledger;

  @override
  ConsumerState<SummarySheet> createState() => _SummarySheetState();
}

class _SummarySheetState extends ConsumerState<SummarySheet> {
  late final _name = TextEditingController(text: _myName);
  bool _saving = false;

  String get _myName => widget.ledger.members.where((m) => m.userId == widget.ledger.me).firstOrNull?.displayName ?? '';

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final me = widget.ledger.me;
    if (me == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(expenseActionsProvider).setMyName(widget.tripId, me, _name.text);
      ref.invalidate(membersProvider(widget.tripId));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isNameRefused(e) ? context.l10n.nameNotAllowed : context.l10n.expNameFailed)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.ledger;
    final total = sumHome(l.expenses);
    final byCategory = [
      for (final c in ExpenseCategory.values) (c: c, sum: sumHome(l.expenses.where((e) => e.category == c))),
    ].where((x) => x.sum > 0).toList()..sort((a, b) => b.sum.compareTo(a.sum));
    // An open balance with someone who left stays.
    final people = l.activeFirst;
    final pair = people.length >= 2 ? (people[0].userId, people[1].userId) : null;
    final balance = pair == null ? null : settle(l.expenses, pair.$1, pair.$2);
    const label = TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Sunset.muted);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.expSummary, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Sunset.ink, borderRadius: BorderRadius.circular(24)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.expWhoOwes, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  if (pair == null)
                    Text(context.l10n.expNeedTwo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17))
                  else if (balance == null)
                    Text(context.l10n.expEven, style: const TextStyle(color: Sunset.sun, fontWeight: FontWeight.w800, fontSize: 26))
                  else ...[
                    Text(
                      context.l10n.homeOwes(l.nameOf(context.l10n, balance.from), l.nameOf(context.l10n, balance.to)),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                    Text(
                      formatWhole(context.l10n, balance.amount, l.home),
                      style: const TextStyle(color: Sunset.sun, fontWeight: FontWeight.w800, fontSize: 34),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.expSplitNote,
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(context.l10n.expWhoPaid, style: label),
            const SizedBox(height: 8),
            for (final m in people.where((m) => m.active || l.expenses.any((e) => e.paidBy == m.userId)))
              Builder(
                builder: (context) {
                  final mine = l.expenses.where((e) => e.paidBy == m.userId);
                  final personal = sumHome(mine.where((e) => !e.isShared));
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        PayerDot(name: l.nameOf(context.l10n, m.userId), index: l.indexOf(m.userId)),
                        const SizedBox(width: 10),
                        Expanded(child: Text(l.nameOf(context.l10n, m.userId), style: const TextStyle(fontWeight: FontWeight.w600))),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(formatWhole(context.l10n, sumHome(mine), l.home), style: const TextStyle(fontWeight: FontWeight.w800)),
                            if (personal > 0)
                              Text(context.l10n.expPersonalPart(formatWhole(context.l10n, personal, l.home)), style: const TextStyle(color: Sunset.muted, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text(context.l10n.expByCategory, style: label)),
                Text(formatWhole(context.l10n, total, l.home), style: label),
              ],
            ),
            const SizedBox(height: 8),
            if (byCategory.isEmpty) Text(context.l10n.expNoneYet, style: const TextStyle(color: Sunset.muted)),
            for (final (:c, :sum) in byCategory)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        ExpenseBadge(category: c, size: 26),
                        const SizedBox(width: 8),
                        Expanded(child: Text(c.label(context.l10n))),
                        Text(formatWhole(context.l10n, sum, l.home), style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0 : sum / total,
                        minHeight: 7,
                        backgroundColor: Colors.white,
                        color: expenseLook(c).bg,
                      ),
                    ),
                  ],
                ),
              ),
            if (l.me != null) ...[
              const SizedBox(height: 12),
              Text(context.l10n.expMyName, style: label),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _name,
                      maxLength: 40,
                      onChanged: (_) => setState(() {}),
                      decoration: fieldDecoration(context.l10n.expNameHint).copyWith(counterText: ''),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size(96, 52), backgroundColor: Sunset.violet),
                    onPressed: _saving || _name.text.trim() == _myName ? null : _saveName,
                    child: Text(context.l10n.save),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
