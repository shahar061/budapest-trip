import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/documents.dart';
import '../data/expenses.dart';
import '../data/maps_link.dart';
import '../data/models.dart';
import '../data/money.dart';
import '../data/providers.dart';
import '../data/safety.dart';
import '../data/stays.dart';
import '../documents/upload_sheet.dart';
import '../l10n.dart';
import '../safety/report_sheet.dart';
import '../theme.dart';
import '../travelers/added_by.dart';
import '../widgets/async_view.dart';
import 'stay_sheet.dart';

/// One color per city on the route, in order; grey for a hotel with no city.
const _cityColors = [Sunset.violet, Sunset.coral, Sunset.mint, Color(0xFF2348E0), Color(0xFFB7791F), Color(0xFFB02E8A)];

Color cityColor(int? stopIndex) => stopIndex == null ? Sunset.muted : _cityColors[stopIndex % _cityColors.length];

String? cityName(Trip trip, int? stopIndex) =>
    stopIndex != null && stopIndex >= 0 && stopIndex < trip.stops.length ? trip.stops[stopIndex] : null;

/// "ש׳ 13.3"
String shortDay(AppLocalizations l10n, DateTime d) => '${shortWeekday(l10n, d)} ${DateFormat('d.M').format(d)}';

/// A hotel's page in Google Maps.
Uri stayMapsUri(Stay s, Trip trip) =>
    mapsPlaceUri(name: s.name, address: s.address, city: cityName(trip, s.stopIndex) ?? tripCityAt(trip, s.lat, s.lng));

/// Everything the stays screen reads, loaded together.
class StaysView {
  const StaysView({required this.trip, required this.stays, required this.expenses, required this.docs});

  final Trip trip;
  final List<Stay> stays;
  final List<Expense> expenses;
  final List<TripDocument> docs;
}

final staysViewProvider = FutureProvider.autoDispose.family<StaysView, String>((ref, tripId) async {
  final (data, stays, expenses, docs) = await (
    ref.watch(tripDataProvider(tripId).future),
    ref.watch(staysProvider(tripId).future),
    ref.watch(expensesProvider(tripId).future),
    ref.watch(documentsProvider(tripId).future),
  ).wait;
  return StaysView(trip: data.trip, stays: stays, expenses: expenses, docs: docs);
});

/// לינה: which nights have a bed, and a card for each booked hotel.
class StaysScreen extends ConsumerWidget {
  const StaysScreen({super.key, required this.tripId});

  final String tripId;

  void _refresh(WidgetRef ref) {
    ref.invalidate(staysProvider(tripId));
    ref.invalidate(expensesProvider(tripId));
    ref.invalidate(documentsProvider(tripId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(staysViewProvider(tripId));
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.staysTitle, style: const TextStyle(fontWeight: FontWeight.w800))),
      floatingActionButton: view.value == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                HapticFeedback.mediumImpact();
                showStaySheet(context, tripId: tripId, trip: view.value!.trip);
              },
              backgroundColor: Sunset.coral,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.l10n.stayHotel, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
      body: AsyncView(
        value: view,
        onRetry: () {
          ref.invalidate(tripDataProvider(tripId));
          _refresh(ref);
        },
        builder: (v) => RefreshIndicator(
          onRefresh: () async {
            _refresh(ref);
            await ref.read(staysViewProvider(tripId).future);
          },
          child: _StaysList(tripId: tripId, view: v),
        ),
      ),
    );
  }
}

class _StaysList extends ConsumerWidget {
  const _StaysList({required this.tripId, required this.view});

  final String tripId;
  final StaysView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = view.trip;
    final hotels = view.stays.where((s) => s.isHotel).toList();
    final transit = view.stays.where((s) => !s.isHotel).toList();
    final cover = nightCoverage(trip, view.stays);

    // By city in route order; hotels with no (known) city last.
    final keys = <int?>[for (var i = 0; i < trip.stops.length; i++) i, null];
    final groups = [
      for (final k in keys)
        (
          stop: k,
          list: hotels.where((h) => k == null ? cityName(trip, h.stopIndex) == null : h.stopIndex == k).toList(),
        ),
    ].where((g) => g.list.isNotEmpty).toList();

    /// A guess at a bedless night's city: the city of the hotel before it.
    int? cityBefore(DateTime night) =>
        hotels.where((h) => h.checkIn.isBefore(night)).lastOrNull?.stopIndex ?? (trip.stops.length == 1 ? 0 : null);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
      children: [
        if (cover.isNotEmpty)
          _NightsCard(
            cover: cover,
            trip: trip,
            onAddHotel: (night) => showStaySheet(
              context,
              tripId: tripId,
              trip: trip,
              draft: StayDraft(checkIn: night, checkOut: DateTime(night.year, night.month, night.day + 1), stopIndex: cityBefore(night)),
            ),
            onTransit: (night) => _run(context, () async {
              await ref.read(stayActionsProvider).addTransitNight(tripId, night, name: context.l10n.stayTransitNight);
              ref.invalidate(staysProvider(tripId));
            }),
          ),
        const SizedBox(height: 18),
        if (hotels.isEmpty) _Empty(onAdd: () => showStaySheet(context, tripId: tripId, trip: trip)),
        for (final g in groups) ...[
          if (trip.stops.length > 1 || g.stop == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
              child: Row(
                children: [
                  Container(width: 12, height: 12, decoration: BoxDecoration(color: cityColor(g.stop), shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Text(cityName(trip, g.stop) ?? context.l10n.stayNoCity, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                ],
              ),
            ),
          for (final s in g.list) ...[
            StayCard(
              stay: s,
              trip: trip,
              docs: view.docs.where((d) => d.stayId == s.id).toList(),
              inExpenses: view.expenses.any((e) => e.stayId == s.id),
              onEdit: () => showStaySheet(context, tripId: tripId, trip: trip, draft: StayDraft.of(s)),
              onUpload: () => showUploadSheet(
                context,
                tripId: tripId,
                trip: trip,
                preset: UploadPreset(stayId: s.id, title: context.l10n.stayDocTitle(s.name), day: s.checkIn),
              ),
              onPaid: () => _run(context, () async {
                await ref.read(stayActionsProvider).save(context.l10n, tripId, StayInput.of(s, payment: StayPayment.paid), id: s.id);
                ref
                  ..invalidate(staysProvider(tripId))
                  ..invalidate(expensesProvider(tripId));
              }),
              onDelete: () => _confirmDelete(context, ref, s),
              onOpenDoc: (d) => _run(context, () => ref.read(docFilesProvider).open(d)),
            ),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 8),
        ],
        if (transit.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Text(context.l10n.stayTransitNights, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in transit)
                InputChip(
                  label: Text('${t.name} · ${shortDay(context.l10n, t.checkIn)}'),
                  backgroundColor: Colors.white,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  deleteButtonTooltipMessage: context.l10n.remove,
                  onDeleted: () => _run(context, () async {
                    await ref.read(stayActionsProvider).delete(t);
                    ref.invalidate(staysProvider(tripId));
                  }),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Stay s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.l10n.placeDeleteTitle(s.name)),
        content: Text(context.l10n.stayDeleteBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(context.l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: Sunset.coralInk),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await _run(context, () async {
      await ref.read(stayActionsProvider).delete(s);
      ref.invalidate(staysProvider(tripId));
    });
  }
}

/// Runs a change and says so when it fails.
Future<void> _run(BuildContext context, Future<void> Function() action) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;
  try {
    await action();
  } on ExpenseException catch (e) {
    messenger?.showSnackBar(SnackBar(content: Text(e.text(l10n))));
  } on DocumentException catch (e) {
    messenger?.showSnackBar(SnackBar(content: Text(e.text(l10n))));
  } catch (_) {
    messenger?.showSnackBar(SnackBar(content: Text(l10n.homeSaveFailed)));
  }
}

class _NightsCard extends StatefulWidget {
  const _NightsCard({required this.cover, required this.trip, required this.onAddHotel, required this.onTransit});

  final List<NightCover> cover;
  final Trip trip;
  final ValueChanged<DateTime> onAddHotel;
  final ValueChanged<DateTime> onTransit;

  @override
  State<_NightsCard> createState() => _NightsCardState();
}

class _NightsCardState extends State<_NightsCard> {
  DateTime? _picked;

  @override
  Widget build(BuildContext context) {
    final cover = widget.cover;
    final covered = cover.where((c) => c.stays.isNotEmpty).length;
    final gaps = cover.where((c) => c.stays.isEmpty).map((c) => c.night).toList();
    final doubles = cover.where((c) => c.stays.where((s) => s.isHotel).length > 1).map((c) => c.night).toList();
    final gap = _picked != null && gaps.any((g) => sameDay(g, _picked!)) ? _picked : gaps.firstOrNull;
    final all = covered == cover.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(context.l10n.nights, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: all ? Sunset.mintTint : Sunset.coralTint, borderRadius: BorderRadius.circular(99)),
                child: Text(
                  context.l10n.stayCovered(covered, cover.length),
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: all ? Sunset.mint : Sunset.coralInk),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: cover.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, i) => _Night(
                cover: cover[i],
                selected: gap != null && sameDay(cover[i].night, gap),
                onTap: cover[i].stays.isEmpty ? () => setState(() => _picked = cover[i].night) : null,
              ),
            ),
          ),
          if (gap != null) ...[
            const SizedBox(height: 12),
            Text(context.l10n.stayMissing(shortDay(context.l10n, gap)), style: const TextStyle(fontWeight: FontWeight.w700, color: Sunset.coralInk)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: () => widget.onAddHotel(gap),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44), backgroundColor: Sunset.coralTint, foregroundColor: Sunset.coralInk),
                    child: Text(context.l10n.stayAddThisNight),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => widget.onTransit(gap),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      foregroundColor: Sunset.ink,
                    ),
                    child: Text(context.l10n.stayThisTransit),
                  ),
                ),
              ],
            ),
          ],
          if (doubles.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              context.l10n.stayDouble(doubles.map((d) => shortDay(context.l10n, d)).join(', ')),
              style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF8A5A00), fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}

class _Night extends StatelessWidget {
  const _Night({required this.cover, required this.selected, this.onTap});

  final NightCover cover;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final label = shortDay(context.l10n, cover.night);
    if (cover.stays.isEmpty) {
      return Semantics(
        button: true,
        selected: selected,
        label: context.l10n.stayNoneOn(label),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 66,
            decoration: BoxDecoration(
              color: selected ? Sunset.coralTint : Sunset.ground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: selected ? Sunset.coral : Sunset.line, width: 2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Sunset.coralInk)),
                Text(context.l10n.stayNone, style: const TextStyle(fontSize: 11, color: Sunset.coralInk)),
              ],
            ),
          ),
        ),
      );
    }
    final hotel = cover.hotel;
    return Tooltip(
      message: cover.stays.map((s) => s.name).join(' + '),
      child: Container(
        width: 66,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(color: hotel == null ? Sunset.ink : cityColor(hotel.stopIndex), borderRadius: BorderRadius.circular(14)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Colors.white)),
            Text(
              hotel?.name ?? context.l10n.stayOnWay,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.9)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
    child: Column(
      children: [
        const CircleAvatar(radius: 30, backgroundColor: Sunset.violetTint, child: Icon(Icons.hotel_rounded, color: Sunset.violet, size: 30)),
        const SizedBox(height: 12),
        Text(context.l10n.stayEmpty, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 6),
        Text(
          context.l10n.stayEmptyHint,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Sunset.muted, height: 1.4),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: onAdd, child: Text(context.l10n.stayFirst)),
      ],
    ),
  );
}

/// One booked hotel: dates, address, confirmation, price, and what is linked to it.
class StayCard extends StatefulWidget {
  const StayCard({
    super.key,
    required this.stay,
    required this.trip,
    required this.docs,
    required this.inExpenses,
    required this.onEdit,
    required this.onUpload,
    required this.onPaid,
    required this.onDelete,
    required this.onOpenDoc,
  });

  final Stay stay;
  final Trip trip;
  final List<TripDocument> docs;
  final bool inExpenses;
  final VoidCallback onEdit;
  final VoidCallback onUpload;
  final VoidCallback onPaid;
  final VoidCallback onDelete;
  final ValueChanged<TripDocument> onOpenDoc;

  @override
  State<StayCard> createState() => _StayCardState();
}

class _StayCardState extends State<StayCard> {
  bool _copied = false;

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.selectionClick();
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.stay;
    final color = cityColor(s.stopIndex);
    final city = cityName(widget.trip, s.stopIndex);
    String when(DateTime d, String? t) => t == null ? shortDay(context.l10n, d) : '${shortDay(context.l10n, d)} · $t';

    return AddedByMark(
      tripId: widget.trip.id,
      userId: s.addedBy,
      child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 6, color: color),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (city != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(99)),
                        child: Text(city, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
                      ),
                    const Spacer(),
                    if (s.provider case final p?) Text(p, style: const TextStyle(color: Sunset.muted, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(s.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, height: 1.2)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _Field(label: context.l10n.stayCheckIn, value: when(s.checkIn, s.checkInTime))),
                    Expanded(child: _Field(label: context.l10n.stayCheckOut, value: when(s.checkOut, s.checkOutTime))),
                    _Field(label: context.l10n.nights, value: '${s.nights}'),
                  ],
                ),
                if (s.address != null || s.hasLocation) ...[
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () => launchUrl(stayMapsUri(s, widget.trip), mode: LaunchMode.externalApplication),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.place_rounded, size: 18, color: Sunset.coral),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              s.address ?? context.l10n.stayOpenMaps,
                              style: const TextStyle(decoration: TextDecoration.underline, decorationColor: Sunset.line),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (s.confirmation != null || s.price != null || s.phone != null) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 20,
                    runSpacing: 8,
                    children: [
                      if (s.confirmation case final c?)
                        InkWell(
                          onTap: () => _copy(c),
                          child: _Field(label: context.l10n.stayTapCopy, value: _copied ? '$c ✓' : c, ltr: true),
                        ),
                      if (s.price case final price? when s.currency != null)
                        _Field(
                          label: context.l10n.stayPrice,
                          value: [formatMoney(context.l10n, price, s.currency!), s.payment?.label(context.l10n)].nonNulls.join(' · '),
                          warn: s.payment == StayPayment.atProperty,
                        ),
                      if (s.phone case final phone?)
                        InkWell(
                          onTap: () => launchUrl(Uri(scheme: 'tel', path: phone)),
                          child: _Field(label: context.l10n.phone, value: phone, ltr: true),
                        ),
                    ],
                  ),
                ],
                if (s.freeCancelUntil case final until?) ...[
                  const SizedBox(height: 10),
                  _Note(text: context.l10n.stayCancelUntil(shortDay(context.l10n, until)), bg: Sunset.mintTint, fg: Sunset.mint),
                ],
                if (s.payment == StayPayment.atProperty && s.price != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
                    decoration: BoxDecoration(color: const Color(0xFFFFF1CC), borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(context.l10n.stayPayThere, style: const TextStyle(fontSize: 13, color: Color(0xFF7A5200))),
                        ),
                        FilledButton(
                          onPressed: widget.onPaid,
                          style: FilledButton.styleFrom(minimumSize: const Size(0, 36), backgroundColor: Sunset.ink, padding: const EdgeInsets.symmetric(horizontal: 14)),
                          child: Text(context.l10n.payPaid, style: const TextStyle(fontSize: 14)),
                        ),
                      ],
                    ),
                  ),
                ],
                if (s.notes case final notes?) ...[
                  const SizedBox(height: 10),
                  Text(notes, style: const TextStyle(color: Sunset.muted, fontSize: 14, height: 1.4)),
                ],
                AddedByLine(
                  tripId: widget.trip.id,
                  userId: s.addedBy,
                  at: s.createdAt,
                  padding: const EdgeInsets.only(top: 12),
                  color: Sunset.ground,
                ),
                for (final d in widget.docs) ...[
                  const SizedBox(height: 8),
                  Material(
                    color: Sunset.violetTint,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => widget.onOpenDoc(d),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            const Icon(Icons.description_rounded, size: 18, color: Sunset.violet),
                            const SizedBox(width: 8),
                            Expanded(child: Text(d.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 20, color: Color(0xFFF6E6E0)),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _Chip(label: context.l10n.edit, icon: Icons.edit_rounded, onTap: widget.onEdit),
                _Chip(label: context.l10n.stayUpload, icon: Icons.upload_file_rounded, onTap: widget.onUpload),
                if (s.url case final url?)
                  _Chip(label: context.l10n.stayBooking, icon: Icons.open_in_new_rounded, onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)),
                if (widget.inExpenses) _Chip(label: context.l10n.stayInExpenses, icon: Icons.receipt_long_rounded),
                _Chip(label: context.l10n.delete, icon: Icons.delete_outline_rounded, onTap: widget.onDelete, danger: true),
                ReportButton(tripId: widget.trip.id, kind: ReportKind.stay, itemId: s.id, userId: s.addedBy),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value, this.warn = false, this.ltr = false});

  final String label;
  final String value;
  final bool warn;
  final bool ltr;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 12, color: Sunset.muted)),
      Text(
        value,
        textDirection: ltr ? TextDirection.ltr : null,
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: warn ? const Color(0xFF8A5A00) : Sunset.ink),
      ),
    ],
  );
}

class _Note extends StatelessWidget {
  const _Note({required this.text, required this.bg, required this.fg});

  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
    child: Text(text, style: TextStyle(fontSize: 13, color: fg, fontWeight: FontWeight.w600)),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.icon, this.onTap, this.danger = false});

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final fg = danger ? Sunset.coralInk : (onTap == null ? Sunset.mint : Sunset.ink);
    return Material(
      color: onTap == null ? Sunset.mintTint : Sunset.ground,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
