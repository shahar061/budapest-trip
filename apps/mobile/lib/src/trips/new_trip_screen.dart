import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../data/destinations.dart';
import '../data/money.dart';
import '../data/providers.dart';
import '../data/safety.dart';
import '../l10n.dart';
import '../theme.dart';

/// A new trip in three short steps, one question each: where, when, who. Creates it with the
/// same `create_trip` as the web's /setup, invites the companions, then opens the trip.
class NewTripScreen extends ConsumerStatefulWidget {
  const NewTripScreen({super.key, this.today});

  /// For tests; defaults to the device clock.
  final DateTime? today;

  @override
  ConsumerState<NewTripScreen> createState() => _NewTripScreenState();
}

class _NewTripScreenState extends ConsumerState<NewTripScreen> {
  final _pages = PageController();
  int _step = 0;

  // Where.
  final _stops = <Destination>[];
  final _query = TextEditingController();
  final _queryFocus = FocusNode();
  List<Destination> _options = const [];
  bool _searching = false;
  String? _searchError;
  Timer? _debounce;
  final _name = TextEditingController();
  bool _nameTouched = false;
  String _localCurrency = '';
  String _homeCurrency = 'ILS';

  // When.
  DateTime? _start;
  DateTime? _end;

  // Who.
  final _partners = <String>[];
  final _mail = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _pages.dispose();
    _query.dispose();
    _queryFocus.dispose();
    _name.dispose();
    _mail.dispose();
    super.dispose();
  }

  bool get _whereDone => _stops.isNotEmpty && _name.text.trim().isNotEmpty && _localCurrency.length == 3;
  bool get _whenDone => _start != null && _end != null;
  bool get _mailBad => _mail.text.trim().isNotEmpty && !isEmail(_mail.text.trim());

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
    setState(() => _step = step);
    _pages.animateToPage(step, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  // ---- Where ----

  void _onQuery(String text) {
    _debounce?.cancel();
    if (text.trim().length < 2) {
      setState(() => _options = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      if (!mounted) return;
      final language = context.l10n.localeName;
      setState(() => _searching = true);
      try {
        final found = await ref.read(destinationSearchProvider).search(text, language: language);
        if (!mounted || _query.text != text) return;
        setState(() {
          _options = found;
          _searchError = null;
        });
      } catch (_) {
        if (mounted) setState(() => _searchError = context.l10n.newSearchFailed);
      } finally {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  void _changeStops(void Function() change) {
    final firstBefore = _stops.firstOrNull;
    setState(() {
      change();
      final first = _stops.firstOrNull;
      if (first != null && (firstBefore == null || !first.samePlace(firstBefore))) _localCurrency = first.localCurrency;
      if (!_nameTouched) _name.text = _stops.isEmpty ? '' : context.l10n.newNameTo(joinNames(context.l10n, [for (final s in _stops) s.name]));
    });
  }

  void _pick(Destination d) {
    HapticFeedback.selectionClick();
    if (_stops.length < maxTripStops && !_stops.any(d.samePlace)) _changeStops(() => _stops.add(d));
    _query.clear();
    setState(() => _options = const []);
    _queryFocus.requestFocus();
  }

  Future<void> _editMoney() async {
    var local = _localCurrency.isEmpty ? null : _localCurrency;
    var home = _homeCurrency;
    final codes = rateCurrencies.toList()..sort();
    final saved = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      backgroundColor: Sunset.ground,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.l10n.newMoney, style: Theme.of(sheet).textTheme.headlineMedium?.copyWith(fontSize: 22)),
                const SizedBox(height: 16),
                for (final (label, value, set) in [
                  (context.l10n.newLocalMoney, local, (String? v) => local = v),
                  (context.l10n.newHomeMoney, home as String?, (String? v) => home = v ?? home),
                ]) ...[
                  DropdownButtonFormField<String>(
                    initialValue: value,
                    decoration: InputDecoration(labelText: label, filled: true, fillColor: Colors.white, border: const OutlineInputBorder()),
                    items: [for (final c in codes) DropdownMenuItem(value: c, child: Text('$c  ${currencySymbol(c)}'))],
                    onChanged: (v) => setSheet(() => set(v)),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 4),
                FilledButton(onPressed: () => Navigator.pop(sheet, true), child: Text(context.l10n.save)),
              ],
            ),
          ),
        ),
      ),
    );
    if (saved == true) {
      setState(() {
        _localCurrency = local ?? '';
        _homeCurrency = home;
      });
    }
  }

  // ---- Who ----

  /// Turns typed or pasted text into email chips. Separators: space, comma, semicolon, new line.
  void _addMails(String text) {
    final found = text.split(RegExp(r'[\s,;]+')).map((s) => s.trim().toLowerCase()).where((s) => s.isNotEmpty);
    final good = found.where(isEmail).toList();
    final bad = found.where((s) => !isEmail(s)).join(' ');
    setState(() {
      for (final m in good) {
        if (!_partners.contains(m) && _partners.length < maxPartners) _partners.add(m);
      }
      _mail.text = bad;
    });
  }

  Future<void> _create() async {
    if (_mail.text.trim().isNotEmpty) _addMails(_mail.text);
    if (_mailBad || _saving) return;
    setState(() => _saving = true);
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l10n = context.l10n;
    try {
      final (id, failed) = await ref
          .read(tripActionsProvider)
          .createTrip(
            destination: joinNames(l10n, [for (final s in _stops) s.name]),
            name: _name.text,
            start: _start!,
            end: _end!,
            stops: _stops,
            localCurrency: _localCurrency,
            homeCurrency: _homeCurrency,
            invite: _partners,
          );
      ref.invalidate(tripsProvider);
      router.go('/t/$id');
      if (failed.isNotEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.newInviteFailed(failed.join(', ')))));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(isNameRefused(e) ? l10n.nameNotAllowed : l10n.newFailed)));
    }
  }

  // ---- Layout ----

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Android back steps back through the wizard before it leaves it.
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_step - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: context.l10n.close,
                      style: IconButton.styleFrom(backgroundColor: Colors.white, fixedSize: const Size.square(44)),
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => context.pop(),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Row(
                        children: [
                          for (var i = 0; i < 3; i++) ...[
                            if (i > 0) const SizedBox(width: 6),
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                height: 6,
                                decoration: BoxDecoration(color: i <= _step ? Sunset.coral : const Color(0xFFF0E2DC), borderRadius: BorderRadius.circular(99)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      context.l10n.newStep(_step + 1),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Sunset.muted),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(controller: _pages, physics: const NeverScrollableScrollPhysics(), children: [_where(), _when(), _who()]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepPage({required String title, String? subtitle, required List<Widget> children, required Widget buttons}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
          children: [
            Text(title, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
            if (subtitle != null) ...[const SizedBox(height: 4), Text(subtitle, style: const TextStyle(fontSize: 15, height: 1.5, color: Sunset.muted))],
            const SizedBox(height: 18),
            ...children,
          ],
        ),
      ),
      Padding(padding: const EdgeInsets.fromLTRB(24, 0, 24, 16), child: buttons),
    ],
  );

  Widget _buttons({required String next, required VoidCallback? onNext, bool back = true, Widget? icon}) => Row(
    children: [
      if (back) ...[
        SizedBox(
          width: 110,
          height: 60,
          child: TextButton(
            onPressed: () => _goTo(_step - 1),
            style: TextButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Sunset.ink, shape: const StadiumBorder()),
            child: Text(context.l10n.back, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(width: 10),
      ],
      Expanded(
        child: SizedBox(
          height: 60,
          child: FilledButton.icon(
            onPressed: onNext,
            style: FilledButton.styleFrom(
              shape: const StadiumBorder(),
              textStyle: const TextStyle(fontFamily: 'Rubik', fontSize: 19, fontWeight: FontWeight.w700),
            ),
            icon: icon,
            label: Text(next),
          ),
        ),
      ),
    ],
  );

  static final _box = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: Sunset.violet, width: 2),
  );

  Widget _where() {
    final shown = _options.where((o) => !_stops.any(o.samePlace)).toList();
    final full = _stops.length >= maxTripStops;
    return _stepPage(
      title: context.l10n.newWhere,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: _box,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final s in _stops)
                InputChip(
                  avatar: Text(flagEmoji(s.countryCode), style: const TextStyle(fontSize: 16)),
                  label: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  backgroundColor: Sunset.violetTint,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  deleteButtonTooltipMessage: context.l10n.newRemove(s.name),
                  onDeleted: () => _changeStops(() => _stops.remove(s)),
                ),
              if (!full)
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 120),
                  child: IntrinsicWidth(
                    child: TextField(
                      controller: _query,
                      focusNode: _queryFocus,
                      autofocus: true,
                      onChanged: _onQuery,
                      onSubmitted: (_) => shown.isNotEmpty ? _pick(shown.first) : null,
                      style: const TextStyle(fontSize: 17),
                      decoration: InputDecoration(
                        hintText: _stops.isEmpty ? context.l10n.newCityHint : context.l10n.newMoreCity,
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (_searching) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator(minHeight: 2)),
        if (_searchError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_searchError!, style: const TextStyle(color: Sunset.coralInk)),
          ),
        if (shown.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Material(
              color: Colors.white,
              elevation: 6,
              shadowColor: const Color(0x401B1036),
              borderRadius: BorderRadius.circular(22),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  children: [
                    for (final o in shown)
                      ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        leading: Text(flagEmoji(o.countryCode), style: const TextStyle(fontSize: 22)),
                        title: Text(o.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: o.region.isEmpty ? null : Text(o.region, style: const TextStyle(color: Sunset.muted)),
                        onTap: () => _pick(o),
                      ),
                  ],
                ),
              ),
            ),
          ),
        if (_stops.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(
            context.l10n.newName,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Sunset.muted),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _name,
            onChanged: (_) => setState(() => _nameTouched = true),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
              suffixIcon: _nameTouched
                  ? null
                  : Padding(
                      padding: const EdgeInsets.all(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFFFFF0C7), borderRadius: BorderRadius.circular(99)),
                        child: Text(
                          context.l10n.newSuggestion,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF6B4A00)),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  _localCurrency.isEmpty ? context.l10n.newPickMoney : context.l10n.newMoneyLine(_localCurrency, _homeCurrency),
                  style: TextStyle(fontSize: 14, color: _localCurrency.isEmpty ? Sunset.coralInk : Sunset.muted),
                ),
              ),
              TextButton(
                onPressed: _editMoney,
                child: Text(context.l10n.change, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ],
      buttons: _buttons(next: context.l10n.newNextWhen, back: false, onNext: _whereDone ? () => _goTo(1) : null),
    );
  }

  Widget _when() {
    final fmt = DateFormat('EEEE d.M', context.l10n.localeName);
    final days = _whenDone ? _end!.difference(_start!).inDays + 1 : 0;
    Widget tile(String label, DateTime? day, bool active) => Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: active ? Sunset.violet : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Sunset.violet, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 13, color: active ? const Color(0xFFE8DBFF) : Sunset.muted)),
            Text(
              day == null ? context.l10n.newPickDay : fmt.format(day),
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: active ? Colors.white : Sunset.ink),
            ),
          ],
        ),
      ),
    );
    return _stepPage(
      title: context.l10n.newWhen,
      children: [
        Row(children: [tile(context.l10n.newLeave, _start, _end == null), const SizedBox(width: 10), tile(context.l10n.newReturn, _end, _end != null)]),
        const SizedBox(height: 14),
        RangeCalendar(
          start: _start,
          end: _end,
          initialMonth: _start ?? widget.today ?? DateTime.now(),
          onChanged: (s, e) => setState(() {
            _start = s;
            _end = e;
          }),
        ),
        if (days > 0) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: const Color(0xFFFFF0C7), borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                const Icon(Icons.wb_sunny_outlined, size: 20, color: Color(0xFF4A3300)),
                const SizedBox(width: 10),
                Text(
                  days == 1 ? context.l10n.daysCount(1) : context.l10n.newLength(context.l10n.daysCount(days), context.l10n.nightsCount(days - 1)),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF4A3300)),
                ),
              ],
            ),
          ),
        ],
      ],
      buttons: _buttons(next: context.l10n.newNextWho, onNext: _whenDone ? () => _goTo(2) : null),
    );
  }

  Widget _who() {
    final flags = {for (final s in _stops) flagEmoji(s.countryCode)}.join(' ');
    final days = _whenDone ? _end!.difference(_start!).inDays + 1 : 0;
    return _stepPage(
      title: context.l10n.newWho,
      subtitle: context.l10n.newWhoHint,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: _box,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final p in _partners)
                InputChip(
                  label: Text(
                    p,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  backgroundColor: Sunset.coralTint,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  deleteButtonTooltipMessage: context.l10n.newRemove(p),
                  onDeleted: () => setState(() => _partners.remove(p)),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 200),
                child: IntrinsicWidth(
                  child: TextField(
                    controller: _mail,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    autocorrect: false,
                    onChanged: (t) => RegExp(r'[\s,;]').hasMatch(t) ? _addMails(t) : setState(() {}),
                    onSubmitted: _addMails,
                    style: const TextStyle(fontSize: 16),
                    decoration: const InputDecoration(
                      hintText: 'name@example.com',
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _mailBad ? context.l10n.newBadMail(_mail.text.trim()) : context.l10n.newSkip,
          style: TextStyle(fontSize: 14, color: _mailBad ? Sunset.coralInk : Sunset.muted),
        ),
        const SizedBox(height: 22),
        Text(
          context.l10n.newPreview,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Sunset.muted),
        ),
        const SizedBox(height: 10),
        Transform.rotate(
          angle: -0.025,
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Sunset.violet,
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [BoxShadow(color: Color(0x4D7B2FF7), blurRadius: 26, offset: Offset(0, 12))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_whenDone)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(color: Sunset.sun, borderRadius: BorderRadius.circular(99)),
                    child: Text(
                      '${DateFormat('d.M').format(_start!)}–${DateFormat('d.M.yy').format(_end!)}',
                      style: const TextStyle(color: Sunset.ink, fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                  ),
                const SizedBox(height: 10),
                Text(
                  _name.text,
                  style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (flags.isNotEmpty) flags,
                    if (days > 0) context.l10n.daysCount(days),
                    if (_partners.isNotEmpty) context.l10n.newWith(_partners.length),
                  ].join(' · '),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.92), fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ],
      buttons: _buttons(
        next: _saving ? context.l10n.newCreating : context.l10n.newGo,
        icon: _saving
            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
            : const Icon(Icons.auto_awesome_rounded),
        onNext: _saving || _mailBad ? null : _create,
      ),
    );
  }
}

/// A month at a time; the first tap picks the start, the second the end.
class RangeCalendar extends StatefulWidget {
  const RangeCalendar({super.key, required this.start, required this.end, required this.initialMonth, required this.onChanged});

  final DateTime? start;
  final DateTime? end;
  final DateTime initialMonth;
  final void Function(DateTime? start, DateTime? end) onChanged;

  @override
  State<RangeCalendar> createState() => _RangeCalendarState();
}

class _RangeCalendarState extends State<RangeCalendar> {
  late DateTime _month = DateTime(widget.initialMonth.year, widget.initialMonth.month);


  void _tap(DateTime d) {
    HapticFeedback.selectionClick();
    final s = widget.start, e = widget.end;
    if (s == null || e != null || d.isBefore(s)) {
      widget.onChanged(d, null);
    } else {
      widget.onChanged(s, d);
    }
  }

  @override
  Widget build(BuildContext context) {
    final first = _month;
    final blanks = weekColumn(context.l10n, first);
    final count = DateTime(first.year, first.month + 1, 0).day;
    final s = widget.start, e = widget.end;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26)),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: context.l10n.newPrevMonth,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
              ),
              Expanded(
                child: Text(
                  sentenceCase(context.l10n, DateFormat('MMMM y', context.l10n.localeName).format(_month)),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: context.l10n.newNextMonth,
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
              ),
            ],
          ),
          Row(
            children: [
              for (final w in narrowWeekdays(context.l10n))
                Expanded(
                  child: Text(
                    w,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Sunset.muted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 4,
            childAspectRatio: 1.15,
            children: [
              for (var i = 0; i < blanks; i++) const SizedBox(),
              for (var n = 1; n <= count; n++) _day(DateTime(first.year, first.month, n), s, e, (blanks + n - 1) % 7),
            ],
          ),
        ],
      ),
    );
  }

  Widget _day(DateTime d, DateTime? s, DateTime? e, int column) {
    final isStart = s != null && d == s;
    final isEnd = e != null && d == e;
    final inRange = s != null && e != null && !d.isBefore(s) && !d.isAfter(e);
    final edge = isStart || isEnd;
    // The band runs between the ends; each end and each row's edge gets a round side. In RTL the
    // week starts on the right, so a row's start is its right side.
    final roundStart = isStart || column == 0;
    final roundEnd = isEnd || column == 6;
    const r = Radius.circular(99);
    return Semantics(
      button: true,
      selected: edge,
      label: DateFormat('EEEE d MMMM', context.l10n.localeName).format(d),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tap(d),
        child: Container(
          decoration: inRange && s != e
              ? BoxDecoration(
                  color: Sunset.violetTint,
                  borderRadius: BorderRadiusDirectional.horizontal(start: roundStart ? r : Radius.zero, end: roundEnd ? r : Radius.zero),
                )
              : null,
          alignment: Alignment.center,
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: edge ? const BoxDecoration(color: Sunset.violet, shape: BoxShape.circle) : null,
            child: Text(
              '${d.day}',
              style: TextStyle(fontSize: 15, fontWeight: edge || inRange ? FontWeight.w700 : FontWeight.w500, color: edge ? Colors.white : Sunset.ink),
            ),
          ),
        ),
      ),
    );
  }
}
