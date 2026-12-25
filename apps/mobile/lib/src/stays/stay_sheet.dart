import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/expenses.dart';
import '../data/maps_link.dart';
import '../data/models.dart';
import '../data/money.dart';
import '../data/providers.dart';
import '../data/stays.dart';
import '../expenses/expense_sheet.dart';
import '../data/errors.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/category.dart';
import 'stays_screen.dart';

/// What the form opens with: an existing hotel to edit, or a few fields for a new one.
class StayDraft {
  const StayDraft({this.stay, this.checkIn, this.checkOut, this.stopIndex});

  factory StayDraft.of(Stay s) => StayDraft(stay: s);

  final Stay? stay;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final int? stopIndex;
}

Future<void> showStaySheet(BuildContext context, {required String tripId, required Trip trip, StayDraft draft = const StayDraft()}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Sunset.ground,
      builder: (context) => StaySheet(tripId: tripId, trip: trip, draft: draft),
    );

/// Add or edit a hotel: name and place (found by search or a Google Maps link), dates, booking
/// details and price.
class StaySheet extends ConsumerStatefulWidget {
  const StaySheet({super.key, required this.tripId, required this.trip, this.draft = const StayDraft()});

  final String tripId;
  final Trip trip;
  final StayDraft draft;

  @override
  ConsumerState<StaySheet> createState() => _StaySheetState();
}

class _StaySheetState extends ConsumerState<StaySheet> {
  Stay? get _s => widget.draft.stay;
  Trip get _trip => widget.trip;

  late final _name = TextEditingController(text: _s?.name ?? '');
  late final _address = TextEditingController(text: _s?.address ?? '');
  late final _confirmation = TextEditingController(text: _s?.confirmation ?? '');
  late final _provider = TextEditingController(text: _s?.provider ?? '');
  late final _phone = TextEditingController(text: _s?.phone ?? '');
  late final _url = TextEditingController(text: _s?.url ?? '');
  late final _price = TextEditingController(text: _s?.price == null ? '' : _plain(_s!.price!));
  late final _notes = TextEditingController(text: _s?.notes ?? '');

  late int? _stop = _s?.stopIndex ?? widget.draft.stopIndex ?? (_trip.stops.length == 1 ? 0 : null);
  late DateTime _in = _s?.checkIn ?? widget.draft.checkIn ?? _trip.startDate;
  late DateTime _out = _s?.checkOut ?? widget.draft.checkOut ?? _trip.endDate;
  late String? _inTime = _s?.checkInTime;
  late String? _outTime = _s?.checkOutTime;
  late String _currency = _s?.currency ?? _trip.localCurrency;
  late StayPayment _payment = _s?.payment ?? StayPayment.paid;
  late DateTime? _freeCancel = _s?.freeCancelUntil;
  late ({double lat, double lng})? _spot = _s?.hasLocation ?? false ? (lat: _s!.lat!, lng: _s!.lng!) : null;

  List<PlaceMatch>? _results;
  bool _searching = false;
  bool _busy = false;
  late bool _more = _s != null && [_s!.phone, _s!.url, _s!.notes, _s!.freeCancelUntil, _s!.checkInTime].any((x) => x != null);
  String? _error;

  static String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

  @override
  void dispose() {
    for (final c in [_name, _address, _confirmation, _provider, _phone, _url, _price, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _search() async {
    final q = _name.text.trim();
    if (q.length < 2) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _searching = true;
      _error = null;
      _results = null;
    });
    final api = ref.read(webApiProvider);
    try {
      if (isWebLink(q)) {
        final p = parseMapsLink(q) ?? await api.resolveMapsLink(widget.tripId, q);
        if (!mounted) return;
        setState(() {
          _spot = (lat: p.lat, lng: p.lng);
          _name.text = p.name ?? '';
        });
      } else {
        final results = await api.searchPlaces(widget.tripId, q);
        if (mounted) setState(() => _results = results);
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e, context.l10n));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _pickDates() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: _trip.startDate.subtract(const Duration(days: 30)),
      lastDate: _trip.endDate.add(const Duration(days: 30)),
      initialDateRange: DateTimeRange(start: _in, end: _out),
      helpText: context.l10n.stayDates,
    );
    if (range == null || !mounted) return;
    setState(() {
      _in = range.start;
      // At least one night.
      _out = sameDay(range.end, range.start) ? range.start.add(const Duration(days: 1)) : range.end;
    });
  }

  Future<String?> _pickTime(String? current, String fallback) async {
    final parts = (current ?? fallback).split(':');
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (t == null) return current;
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _pickCancel() async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: _in,
      initialDate: _freeCancel ?? (_in.isAfter(DateTime.now()) ? DateTime.now() : _in),
    );
    if (d != null && mounted) setState(() => _freeCancel = d);
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty || isWebLink(name)) {
      setState(() => _error = context.l10n.stayNeedsName);
      return;
    }
    final priceText = _price.text.trim();
    final price = priceText.isEmpty ? null : parseAmount(priceText);
    if (priceText.isNotEmpty && price == null) {
      setState(() => _error = context.l10n.stayBadPrice);
      return;
    }
    final input = StayInput(
      kind: _s?.kind ?? 'hotel',
      name: name,
      stopIndex: _stop,
      address: _address.text,
      lat: _spot?.lat,
      lng: _spot?.lng,
      checkIn: _in,
      checkOut: _out,
      checkInTime: _inTime,
      checkOutTime: _outTime,
      confirmation: _confirmation.text,
      provider: _provider.text,
      url: _url.text,
      phone: _phone.text,
      price: price,
      currency: price == null ? null : _currency,
      payment: price == null ? null : _payment,
      freeCancelUntil: _freeCancel,
      notes: _notes.text,
    );
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = context.l10n;
    try {
      await ref.read(stayActionsProvider).save(l10n, widget.tripId, input, id: _s?.id);
      _done();
    } on ExpenseException catch (e) {
      // The hotel itself was saved.
      _done();
      messenger?.showSnackBar(SnackBar(content: Text(e.text(l10n))));
    } on Exception catch (_) {
      if (mounted) setState(() => _error = context.l10n.staySaveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _done() {
    ref
      ..invalidate(staysProvider(widget.tripId))
      ..invalidate(expensesProvider(widget.tripId));
    HapticFeedback.mediumImpact();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = text.titleSmall?.copyWith(fontWeight: FontWeight.w700);
    final nights = DateTime.utc(_out.year, _out.month, _out.day).difference(DateTime.utc(_in.year, _in.month, _in.day)).inDays;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_s == null ? context.l10n.stayNew : context.l10n.stayEdit, style: text.headlineMedium),
            const SizedBox(height: 14),
            TextField(
              controller: _name,
              autofocus: _s == null,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              onChanged: (_) {
                if (_results != null) setState(() => _results = null);
              },
              decoration: fieldDecoration(
                context.l10n.stayName,
                prefixIcon: const Icon(Icons.hotel_rounded),
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                      )
                    : IconButton(tooltip: context.l10n.stayFind, icon: const Icon(Icons.search_rounded), onPressed: _search),
              ),
            ),
            if (_results case final results?) ...[
              const SizedBox(height: 10),
              _Results(
                results: results,
                onPick: (m) {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _name.text = m.name;
                    _spot = (lat: m.lat, lng: m.lng);
                    if (_address.text.trim().isEmpty && m.address != null) _address.text = m.address!;
                    _results = null;
                  });
                },
              ),
            ] else if (_spot != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Sunset.mint, size: 18),
                  const SizedBox(width: 6),
                  Expanded(child: Text(context.l10n.placeLocated, style: const TextStyle(color: Sunset.mint, fontWeight: FontWeight.w600))),
                  TextButton(onPressed: () => setState(() => _spot = null), child: Text(context.l10n.noLocation)),
                ],
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: _address,
              decoration: fieldDecoration(context.l10n.stayAddress, prefixIcon: const Icon(Icons.place_rounded)),
            ),
            if (_trip.stops.length > 1) ...[
              const SizedBox(height: 18),
              Text(context.l10n.stayCity, style: label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (i, city) in _trip.stops.indexed)
                    PillChip(label: city, selected: _stop == i, onTap: () => setState(() => _stop = i)),
                ],
              ),
            ],
            const SizedBox(height: 18),
            Text(context.l10n.stayDatesLabel, style: label),
            const SizedBox(height: 8),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: _pickDates,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.date_range_rounded, color: Sunset.violet),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text('${shortDay(context.l10n, _in)} – ${shortDay(context.l10n, _out)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      ),
                      Text(context.l10n.nightsCount(nights), style: const TextStyle(color: Sunset.muted)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _confirmation,
                    textDirection: TextDirection.ltr,
                    decoration: fieldDecoration(context.l10n.stayConfirmation, prefixIcon: const Icon(Icons.confirmation_number_rounded)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Autocomplete<String>(
              initialValue: TextEditingValue(text: _provider.text),
              optionsBuilder: (v) => stayProviders(context.l10n).where((p) => p.toLowerCase().contains(v.text.toLowerCase())),
              onSelected: (v) => _provider.text = v,
              fieldViewBuilder: (context, controller, focus, onSubmit) => TextField(
                controller: controller,
                focusNode: focus,
                onChanged: (v) => _provider.text = v,
                decoration: fieldDecoration(context.l10n.stayProvider, prefixIcon: const Icon(Icons.storefront_rounded)),
              ),
            ),
            const SizedBox(height: 18),
            Text(context.l10n.stayTotal, style: label),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: fieldDecoration(context.l10n.optional, prefixIcon: const Icon(Icons.payments_rounded)),
                  ),
                ),
                const SizedBox(width: 8),
                for (final c in currencyChoices(_trip, _s?.currency))
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: PillChip(label: c, selected: _currency == c, onTap: () => setState(() => _currency = c)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedButton<StayPayment>(
              segments: [for (final p in StayPayment.values) ButtonSegment(value: p, label: Text(p.label(context.l10n)))],
              selected: {_payment},
              onSelectionChanged: (s) => setState(() => _payment = s.first),
              showSelectedIcon: false,
            ),
            if (_payment == StayPayment.paid && _s?.payment != StayPayment.paid)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(context.l10n.stayPaidHint, style: const TextStyle(color: Sunset.muted, fontSize: 13)),
              ),
            const SizedBox(height: 10),
            if (!_more)
              TextButton.icon(
                onPressed: () => setState(() => _more = true),
                icon: const Icon(Icons.expand_more_rounded),
                label: Text(context.l10n.stayMore),
              )
            else ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _TimeButton(
                      label: context.l10n.stayInFrom,
                      value: _inTime,
                      onTap: () async {
                        final t = await _pickTime(_inTime, '15:00');
                        if (mounted) setState(() => _inTime = t);
                      },
                      onClear: () => setState(() => _inTime = null),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TimeButton(
                      label: context.l10n.stayOutBy,
                      value: _outTime,
                      onTap: () async {
                        final t = await _pickTime(_outTime, '11:00');
                        if (mounted) setState(() => _outTime = t);
                      },
                      onClear: () => setState(() => _outTime = null),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _TimeButton(
                label: context.l10n.stayCancelBy,
                value: _freeCancel == null ? null : shortDay(context.l10n, _freeCancel!),
                icon: Icons.event_available_rounded,
                onTap: _pickCancel,
                onClear: () => setState(() => _freeCancel = null),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: fieldDecoration(context.l10n.phone, prefixIcon: const Icon(Icons.call_rounded)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _url,
                keyboardType: TextInputType.url,
                textDirection: TextDirection.ltr,
                decoration: fieldDecoration(context.l10n.stayLink, prefixIcon: const Icon(Icons.link_rounded)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notes,
                minLines: 1,
                maxLines: 4,
                maxLength: 2000,
                buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
                decoration: fieldDecoration(context.l10n.stayNotes, prefixIcon: const Icon(Icons.notes_rounded)),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: Text(_busy ? context.l10n.saving : (_s == null ? context.l10n.stayAdd : context.l10n.save)),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({required this.label, required this.value, required this.onTap, required this.onClear, this.icon = Icons.schedule_rounded});

  final String label;
  final String? value;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
        child: Row(
          children: [
            Icon(icon, color: Sunset.muted, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 12, color: Sunset.muted)),
                  Text(value ?? context.l10n.notEntered, style: TextStyle(fontWeight: FontWeight.w700, color: value == null ? Sunset.muted : Sunset.ink)),
                ],
              ),
            ),
            if (value != null)
              IconButton(tooltip: context.l10n.clear, icon: const Icon(Icons.close_rounded, size: 18), onPressed: onClear)
            else
              const SizedBox(height: 48),
          ],
        ),
      ),
    ),
  );
}

class _Results extends StatelessWidget {
  const _Results({required this.results, required this.onPick});

  final List<PlaceMatch> results;
  final ValueChanged<PlaceMatch> onPick;

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return Text(context.l10n.placeNoResults, style: const TextStyle(color: Sunset.muted));
    }
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          for (final (i, m) in results.take(5).indexed) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16, color: Sunset.ground),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Sunset.violetTint, foregroundColor: Sunset.violet, child: Icon(Icons.hotel_rounded)),
              title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: m.address == null ? null : Text(m.address!, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => onPick(m),
            ),
          ],
        ],
      ),
    );
  }
}
