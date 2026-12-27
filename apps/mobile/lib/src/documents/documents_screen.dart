import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/documents.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../data/safety.dart';
import '../l10n.dart';
import '../safety/report_sheet.dart';
import '../theme.dart';
import '../travelers/added_by.dart';
import '../widgets/async_view.dart';
import '../widgets/onward_chevron.dart';
import 'upload_sheet.dart';

/// Each document kind's tile colors and icon.
({Color bg, Color fg, IconData icon}) docLook(DocumentKind k) => switch (k) {
  DocumentKind.flight => (bg: Sunset.violetTint, fg: Sunset.violet, icon: Icons.flight_rounded),
  DocumentKind.lodging => (bg: Sunset.mintTint, fg: Sunset.mint, icon: Icons.hotel_rounded),
  DocumentKind.ticket => (bg: Sunset.coralTint, fg: Sunset.coralInk, icon: Icons.confirmation_number_rounded),
  DocumentKind.insurance => (bg: const Color(0xFFE3ECFF), fg: const Color(0xFF2B5BD7), icon: Icons.health_and_safety_rounded),
  DocumentKind.passport => (bg: const Color(0xFFFFF0C7), fg: const Color(0xFF8A5A00), icon: Icons.badge_rounded),
  DocumentKind.other => (bg: const Color(0xFFF3EEF8), fg: Sunset.muted, icon: Icons.description_rounded),
};

class KindTile extends StatelessWidget {
  const KindTile({super.key, required this.kind, this.size = 44});

  final DocumentKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (:bg, :fg, :icon) = docLook(kind);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.32)),
      child: Icon(icon, color: fg, size: size * 0.52),
    );
  }
}

String _dateText(AppLocalizations l10n, DateTime d) => '${weekdayName(l10n, d)} ${DateFormat('d.M').format(d)}';

/// The trip's documents and which of them this phone keeps.
class Wallet {
  const Wallet({required this.docs, required this.offline, required this.data});

  final List<TripDocument> docs;
  final Set<String> offline;
  final TripData data;

  String subtitle(AppLocalizations l10n, TripDocument doc) {
    final item = data.items.where((i) => i.id == doc.itineraryItemId).firstOrNull;
    return [
      if (doc.relevantOn case final d?) _dateText(l10n, d),
      if (item != null) data.itemTitle(item),
      formatBytes(doc.sizeBytes),
    ].nonNulls.join(' · ');
  }
}

final walletProvider = FutureProvider.autoDispose.family<Wallet, String>((ref, tripId) async {
  final (docs, data) = await (ref.watch(documentsProvider(tripId).future), ref.watch(tripDataProvider(tripId).future)).wait;
  // The offline sync can take a while on first open; show the list without it, then mark copies.
  final offline = ref.watch(offlineDocsProvider(tripId)).value ?? const <String>{};
  return Wallet(docs: docs, offline: offline, data: data);
});

int _byDate(TripDocument a, TripDocument b) {
  final da = a.relevantOn, db = b.relevantOn;
  if (da != null && db != null && da != db) return da.compareTo(db);
  if (da != null && db == null) return -1;
  if (da == null && db != null) return 1;
  return a.createdAt.compareTo(b.createdAt);
}

/// מסמכים: the next relevant document up top, then everything grouped by kind.
class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key, required this.tripId, this.now, this.openAdd = false});

  final String tripId;

  /// Fixed in tests; the clock otherwise.
  final DateTime? now;

  /// Opens the upload form once loaded (from the + sheet).
  final bool openAdd;

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  late bool _openAdd = widget.openAdd;

  String get tripId => widget.tripId;

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(walletProvider(tripId));
    final syncing = ref.watch(offlineDocsProvider(tripId)).isLoading;
    final now = widget.now;
    if (_openAdd && wallet.value != null) {
      _openAdd = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showUploadSheet(context, tripId: tripId, trip: wallet.value!.data.trip);
      });
    }
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.docsTitle, style: const TextStyle(fontWeight: FontWeight.w800))),
      floatingActionButton: wallet.value == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                HapticFeedback.mediumImpact();
                showUploadSheet(context, tripId: tripId, trip: wallet.value!.data.trip);
              },
              backgroundColor: Sunset.coral,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              icon: const Icon(Icons.upload_rounded),
              label: Text(context.l10n.docUpload, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
      body: AsyncView(
        value: wallet,
        onRetry: () => ref.invalidate(documentsProvider(tripId)),
        builder: (w) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(documentsProvider(tripId));
            await ref.read(walletProvider(tripId).future);
          },
          child: _WalletList(wallet: w, now: now ?? DateTime.now(), syncing: syncing, tripId: tripId),
        ),
      ),
    );
  }
}

class _WalletList extends StatelessWidget {
  const _WalletList({required this.wallet, required this.now, required this.syncing, required this.tripId});

  final Wallet wallet;
  final DateTime now;
  final bool syncing;
  final String tripId;

  @override
  Widget build(BuildContext context) {
    final today = DateTime(now.year, now.month, now.day);
    final docs = wallet.docs;
    final next = (docs.where((d) => !d.isSensitive && d.relevantOn != null && !d.relevantOn!.isBefore(today)).toList()..sort(_byDate))
        .firstOrNull;
    final groups = [
      for (final k in DocumentKind.values) (kind: k, docs: docs.where((d) => d.kind == k && d.id != next?.id).toList()..sort(_byDate)),
    ].where((g) => g.docs.isNotEmpty);

    void open(TripDocument d) => showDocSheet(context, tripId: tripId, doc: d, wallet: wallet);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
      children: [
        if (docs.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Column(
              children: [
                const KindTile(kind: DocumentKind.other, size: 72),
                const SizedBox(height: 14),
                Text(
                  context.l10n.docsEmpty,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Sunset.muted, height: 1.5),
                ),
              ],
            ),
          ),
        if (next != null) ...[
          _Heading(context.l10n.todayNext),
          AddedByMark(
            tripId: tripId,
            userId: next.uploadedBy,
            child: _NextUp(doc: next, wallet: wallet, onDetails: () => open(next)),
          ),
          const SizedBox(height: 8),
        ],
        for (final g in groups) ...[
          _Heading(g.kind.label(context.l10n)),
          for (final d in g.docs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AddedByMark(
                tripId: tripId,
                userId: d.uploadedBy,
                child: _DocRow(doc: d, wallet: wallet, syncing: syncing, onTap: () => open(d)),
              ),
            ),
          const SizedBox(height: 4),
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, color: Sunset.muted, fontSize: 13)),
  );
}

class _OfflineBadge extends StatelessWidget {
  const _OfflineBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: Sunset.mintTint, borderRadius: BorderRadius.circular(99)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.offline_pin_rounded, size: 15, color: Sunset.mint),
        const SizedBox(width: 4),
        Text(context.l10n.docOnPhone, style: const TextStyle(color: Sunset.mint, fontSize: 12, fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

class _NextUp extends ConsumerWidget {
  const _NextUp({required this.doc, required this.wallet, required this.onDetails});

  final TripDocument doc;
  final Wallet wallet;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = wallet.subtitle(context.l10n, doc);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Sunset.ink,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [BoxShadow(color: Color(0x331B1036), blurRadius: 24, offset: Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              KindTile(kind: doc.kind, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  doc.kind.one(context.l10n),
                  style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
                ),
              ),
              if (wallet.offline.contains(doc.id)) const _OfflineBadge(),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: onDetails,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doc.title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, height: 1.2)),
                if (sub.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Sunset.sun, foregroundColor: Sunset.ink),
            onPressed: () => openDocument(context, ref, doc),
            icon: const Icon(Icons.open_in_new_rounded),
            label: Text(doc.kind == DocumentKind.flight ? context.l10n.docOpenPass : context.l10n.docOpenDoc),
          ),
        ],
      ),
    );
  }
}

class _DocRow extends StatelessWidget {
  const _DocRow({required this.doc, required this.wallet, required this.syncing, required this.onTap});

  final TripDocument doc;
  final Wallet wallet;
  final bool syncing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sensitive = doc.isSensitive;
    final sub = wallet.subtitle(context.l10n, doc);
    final kept = wallet.offline.contains(doc.id);
    return Material(
      color: sensitive ? const Color(0xFFFFF0C7) : Colors.white,
      borderRadius: BorderRadius.circular(Sunset.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(Sunset.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              KindTile(kind: sensitive ? DocumentKind.passport : doc.kind),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sensitive ? context.l10n.docProtected(doc.title) : doc.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    Text(
                      sub.isNotEmpty ? sub : (sensitive ? context.l10n.docOpensAfter : doc.kind.one(context.l10n)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Sunset.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (kept)
                Tooltip(message: context.l10n.docOnPhone, child: const Icon(Icons.offline_pin_rounded, color: Sunset.mint))
              else if (doc.availableOffline && syncing)
                const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Sunset.mint))
              else
                const OnwardChevron(color: Sunset.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens [doc] in the phone's viewer, with a message when it can't.
Future<void> openDocument(BuildContext context, WidgetRef ref, TripDocument doc) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  try {
    await ref.read(docFilesProvider).open(doc);
  } on DocumentException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.text(l10n))));
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.docOpenFailed)));
  }
}

Future<void> showDocSheet(BuildContext context, {required String tripId, required TripDocument doc, required Wallet wallet}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Sunset.ground,
      builder: (context) => DocSheet(tripId: tripId, doc: doc, wallet: wallet),
    );

/// One document: open it (after a tap for sensitive ones), keep it on the phones, delete it.
class DocSheet extends ConsumerStatefulWidget {
  const DocSheet({super.key, required this.tripId, required this.doc, required this.wallet});

  final String tripId;
  final TripDocument doc;
  final Wallet wallet;

  @override
  ConsumerState<DocSheet> createState() => _DocSheetState();
}

class _DocSheetState extends ConsumerState<DocSheet> {
  late bool _offline = widget.doc.availableOffline;
  bool _revealed = false;
  bool _confirmDelete = false;
  bool _busy = false;

  Future<void> _setOffline(bool on) async {
    setState(() => _offline = on);
    try {
      await ref.read(docFilesProvider).setOffline(widget.doc, on);
      ref.invalidate(documentsProvider(widget.tripId));
    } catch (_) {
      if (!mounted) return;
      setState(() => _offline = !on);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.docChangeFailed)));
    }
  }

  Future<void> _delete() async {
    setState(() => _busy = true);
    try {
      await ref.read(docFilesProvider).delete(widget.doc);
      ref.invalidate(documentsProvider(widget.tripId));
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.docDeleteFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.doc;
    final hidden = doc.isSensitive && !_revealed;
    final kept = widget.wallet.offline.contains(doc.id);
    final sub = widget.wallet.subtitle(context.l10n, doc);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              KindTile(kind: doc.kind, size: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doc.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    Text([doc.kind.one(context.l10n), if (sub.isNotEmpty) sub].join(' · '), style: const TextStyle(color: Sunset.muted, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          AddedByLine(tripId: widget.tripId, userId: doc.uploadedBy, at: doc.createdAt, padding: const EdgeInsets.only(top: 14)),
          const SizedBox(height: 18),
          if (hidden)
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFFF0C7), foregroundColor: const Color(0xFF8A5A00)),
              onPressed: () => setState(() => _revealed = true),
              icon: const Icon(Icons.visibility_rounded),
              label: Text(context.l10n.docShowSensitive),
            )
          else
            FilledButton.icon(
              onPressed: () => openDocument(context, ref, doc),
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(context.l10n.open),
            ),
          const SizedBox(height: 12),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: SwitchListTile(
              value: _offline,
              onChanged: _busy ? null : _setOffline,
              activeThumbColor: Colors.white,
              activeTrackColor: Sunset.mint,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              secondary: const Icon(Icons.offline_pin_rounded, color: Sunset.mint),
              title: Text(context.l10n.docOnPhone, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(kept ? context.l10n.docKept : (_offline ? context.l10n.docKeeping : context.l10n.docWillKeep)),
            ),
          ),
          const SizedBox(height: 8),
          if (_confirmDelete)
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Sunset.coralInk),
                    onPressed: _busy ? null : _delete,
                    child: Text(context.l10n.docDeleteForever),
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
              style: TextButton.styleFrom(foregroundColor: Sunset.coralInk, minimumSize: const Size.fromHeight(48)),
              onPressed: () => setState(() => _confirmDelete = true),
              child: Text(context.l10n.docDelete),
            ),
          ReportButton(tripId: widget.tripId, kind: ReportKind.document, itemId: doc.id, userId: doc.uploadedBy),
        ],
      ),
    );
  }
}
