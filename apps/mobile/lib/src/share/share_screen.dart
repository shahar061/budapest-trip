import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../imports/ai_permission.dart';
import '../imports/import_allowance.dart';
import '../data/errors.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/category.dart';
import 'share_intake.dart';

/// Same limit as the import sheet: shorter text without a link has nothing to read.
const _textMin = 80;
const _textMax = 30000;

/// The trip a share goes to by default: the one open last, else the one happening now, else the
/// next one coming up, else the newest.
Trip? defaultShareTrip(List<Trip> trips, DateTime now, String? last) {
  if (trips.isEmpty) return null;
  final byLast = trips.where((t) => t.id == last).firstOrNull;
  if (byLast != null) return byLast;
  final today = DateTime(now.year, now.month, now.day);
  final current = trips.where((t) => !today.isBefore(t.startDate) && !today.isAfter(t.endDate)).firstOrNull;
  if (current != null) return current;
  final upcoming = trips.where((t) => t.startDate.isAfter(today)).toList()..sort((a, b) => a.startDate.compareTo(b.startDate));
  return upcoming.firstOrNull ?? trips.first;
}

/// Shown when a link is shared into the app: pick the trip and start the import.
class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen({super.key, this.now});

  /// Fixed in tests; the clock otherwise.
  final DateTime? now;

  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  String? _tripId;
  bool _sending = false;
  String? _error;

  /// They answered "not now" to the AI question.
  bool _declined = false;

  void _changed() => setState(() {
    _error = null;
    _declined = false;
  });

  @override
  void initState() {
    super.initState();
    // A second share while this screen is open replaces the first.
    shareInbox.addListener(_changed);
  }

  @override
  void dispose() {
    shareInbox.removeListener(_changed);
    super.dispose();
  }

  void _close() {
    shareInbox.value = null;
    context.go(lastTripId == null ? '/' : '/t/$lastTripId/today');
  }

  Future<void> _send(String tripId, String text) async {
    final link = sharedLink(text);
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final api = ref.read(webApiProvider);
      final id = await importWithPermission(
        context,
        ref,
        () => link != null
            ? api.importLink(tripId, link)
            : api.importText(tripId, text.substring(0, text.length.clamp(0, _textMax))),
      );
      if (id == null) {
        if (mounted) setState(() => _declined = true);
        return;
      }
      ref.invalidate(importsProvider(tripId));
      ref.invalidate(importAllowanceProvider(tripId));
      HapticFeedback.mediumImpact();
      shareInbox.value = null;
      lastTripId = tripId;
      if (!mounted) return;
      context.go('/t/$tripId/today');
      context.push('/t/$tripId/imports/$id');
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e, context.l10n));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = shareInbox.value ?? '';
    final link = sharedLink(text);
    final usable = link != null || text.length >= _textMin;
    final trips = ref.watch(tripsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(tooltip: context.l10n.close, icon: const Icon(Icons.close_rounded), onPressed: _close),
        title: Text(context.l10n.shareTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: AsyncView(
        value: trips,
        onRetry: () => ref.invalidate(tripsProvider),
        builder: (list) {
          final chosen = list.where((t) => t.id == _tripId).firstOrNull ?? defaultShareTrip(list, widget.now ?? DateTime.now(), lastTripId);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              _SharedCard(text: text, link: link),
              const SizedBox(height: 22),
              if (chosen == null)
                Text(context.l10n.shareNoTrips, style: const TextStyle(color: Sunset.muted))
              else ...[
                Text(context.l10n.shareWhichTrip, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Sunset.muted)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in list)
                      PillChip(
                        label: '${t.name} · ${DateFormat('d.M').format(t.startDate)}',
                        selected: t.id == chosen.id,
                        onTap: () => setState(() => _tripId = t.id),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                if (!usable)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      context.l10n.shareNoLink,
                      style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600),
                    ),
                  ),
                if (_declined) const AiDeclinedNote(),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_error!, style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600)),
                  ),
                FilledButton.icon(
                  onPressed: _sending || !usable ? null : () => _send(chosen.id, text),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text(_sending ? context.l10n.sending : context.l10n.importFind),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SharedCard extends StatelessWidget {
  const _SharedCard({required this.text, required this.link});

  final String text;
  final String? link;

  @override
  Widget build(BuildContext context) {
    final host = link == null ? null : Uri.tryParse(link!)?.host.replaceFirst('www.', '');
    final (label, color) = switch (host) {
      final h? when h.contains('tiktok') => (context.l10n.srcTiktok, Sunset.ink),
      final h? when h.contains('instagram') => (context.l10n.srcInstagram, Sunset.coral),
      null => (context.l10n.srcText, Sunset.violet),
      _ => (context.l10n.srcArticle, Sunset.violet),
    };
    final caption = link == null ? text : text.replaceFirst(link!, '').trim();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Sunset.sun,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [BoxShadow(color: Color(0x40FFC233), blurRadius: 24, offset: Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(backgroundColor: Sunset.ink, foregroundColor: Sunset.sun, child: Icon(Icons.auto_awesome_rounded)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(context.l10n.shareWillFind, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Sunset.ink)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
                child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          if (caption.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(caption, maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Sunset.ink, height: 1.4)),
          ],
          if (link != null) ...[
            const SizedBox(height: 8),
            Text(
              link!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: Sunset.ink, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }
}
