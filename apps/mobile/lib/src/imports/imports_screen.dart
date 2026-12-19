import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../add/import_sheet.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/category.dart';

/// Every import of the trip, newest first.
class ImportsScreen extends ConsumerWidget {
  const ImportsScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imports = ref.watch(importsProvider(tripId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('ייבוא', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Sunset.coral,
        foregroundColor: Colors.white,
        onPressed: () => showImportSheet(context, tripId),
        icon: const Icon(Icons.add_link_rounded),
        label: const Text('קישור חדש', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: AsyncView(
        value: imports,
        onRetry: () => ref.invalidate(importsProvider(tripId)),
        builder: (list) => RefreshIndicator(
          onRefresh: () => ref.refresh(importsProvider(tripId).future),
          child: list.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(32),
                  children: const [
                    SizedBox(height: 80),
                    Icon(Icons.auto_awesome_rounded, size: 48, color: Sunset.sun),
                    SizedBox(height: 12),
                    Text(
                      'עוד לא ייבאתם כלום.\nהדביקו קישור לסרטון או לכתבה, ונמצא בו מקומות.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Sunset.muted, height: 1.5),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _ImportRow(import: list[i], onTap: () => context.push('/t/$tripId/imports/${list[i].id}')),
                ),
        ),
      ),
    );
  }
}

class _ImportRow extends StatelessWidget {
  const _ImportRow({required this.import, required this.onTap});

  final VideoImport import;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = import;
    final (color, fg) = switch (v.status) {
      'ready' => (Sunset.mintTint, Sunset.mint),
      'failed' => (Sunset.coralTint, Sunset.coralInk),
      _ => (Sunset.violetTint, Sunset.violet),
    };
    return ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: CircleAvatar(backgroundColor: Sunset.sun, foregroundColor: Sunset.ink, child: Icon(_platformIcon(v.platform))),
      title: Text(
        v.title ?? v.url ?? v.platformLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${v.platformLabel} · ${DateFormat('d.M HH:mm').format(v.createdAt.toLocal())}'),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
        child: Text(
          v.statusLabel,
          style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12),
        ),
      ),
      onTap: onTap,
    );
  }
}

IconData _platformIcon(String? platform) => switch (platform) {
  'tiktok' || 'instagram' || 'upload' => Icons.play_circle_rounded,
  'article' => Icons.article_rounded,
  'text' => Icons.notes_rounded,
  _ => Icons.link_rounded,
};

/// One import: progress while it runs, then the places found, to add to the pool.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key, required this.tripId, required this.importId});

  final String tripId;
  final String importId;

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  /// The candidates to add. Starts as every new one, once the import is ready.
  Set<String>? _chosen;
  bool _busy = false;

  Future<void> _add(ImportDetail d) async {
    final chosen = d.candidates.where((c) => _chosen!.contains(c.id) && !c.accepted).toList();
    if (chosen.isEmpty) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final n = await ref.read(tripActionsProvider).addCandidates(tripId: widget.tripId, from: d.import, candidates: chosen);
      HapticFeedback.mediumImpact();
      messenger.showSnackBar(SnackBar(content: Text(n == 1 ? 'מקום אחד נוסף למאגר' : '$n מקומות נוספו למאגר')));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('השמירה נכשלה. בדקו את החיבור ונסו שוב.')));
    } finally {
      ref.invalidate(tripDataProvider(widget.tripId));
      ref.invalidate(importDetailProvider(widget.importId));
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _retry() async {
    setState(() => _busy = true);
    try {
      await ref.read(webApiProvider).retryImport(widget.tripId, widget.importId);
      ref.invalidate(importDetailProvider(widget.importId));
      ref.invalidate(importsProvider(widget.tripId));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(importDetailProvider(widget.importId));
    // Keep the list fresh behind this screen.
    ref.listen(importDetailProvider(widget.importId), (prev, next) {
      if (prev?.value?.import.status != next.value?.import.status) ref.invalidate(importsProvider(widget.tripId));
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('ייבוא', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: AsyncView(
        value: detail,
        onRetry: () => ref.invalidate(importDetailProvider(widget.importId)),
        builder: (d) {
          final v = d.import;
          final pending = d.candidates.where((c) => !c.accepted).toList();
          if (v.status == 'ready') _chosen ??= {for (final c in pending) c.id};
          final chosenCount = pending.where((c) => _chosen?.contains(c.id) ?? false).length;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    _Source(import: v),
                    const SizedBox(height: 14),
                    if (!v.done) _Progress(import: v),
                    if (v.status == 'failed') _Failed(import: v, busy: _busy, onRetry: _retry),
                    if (v.status == 'ready') ...[
                      if (v.summary != null && v.summary!.isNotEmpty) ...[
                        Text(v.summary!, style: const TextStyle(height: 1.5)),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        d.candidates.isEmpty ? 'לא מצאנו מקומות בקישור הזה.' : 'מצאנו ${d.candidates.length} מקומות',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      for (final c in d.candidates)
                        _CandidateTile(
                          candidate: c,
                          chosen: _chosen?.contains(c.id) ?? false,
                          onChanged: (on) => setState(() => on ? _chosen!.add(c.id) : _chosen!.remove(c.id)),
                        ),
                    ],
                  ],
                ),
              ),
              if (v.status == 'ready' && pending.isNotEmpty)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: FilledButton(
                      onPressed: _busy || chosenCount == 0 ? null : () => _add(d),
                      child: Text(_busy ? 'מוסיפים…' : 'הוספה למאגר ($chosenCount)'),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Source extends StatelessWidget {
  const _Source({required this.import});

  final VideoImport import;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
    child: Row(
      children: [
        CircleAvatar(backgroundColor: Sunset.sun, foregroundColor: Sunset.ink, child: Icon(_platformIcon(import.platform))),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                import.title ?? import.platformLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (import.url != null)
                Text(
                  import.url!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: Sunset.muted, fontSize: 12),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.import});

  final VideoImport import;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Sunset.violet, Sunset.coral]),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${import.statusLabel}…',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: import.progress),
            duration: const Duration(milliseconds: 600),
            builder: (context, value, _) =>
                LinearProgressIndicator(value: value, minHeight: 8, color: Sunset.sun, backgroundColor: Colors.white24),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'לוקח בערך דקה. אפשר לסגור, נמשיך ברקע ותמצאו את זה ב״עוד״ > ״ייבוא״.',
          style: TextStyle(color: Colors.white, height: 1.4),
        ),
      ],
    ),
  );
}

class _Failed extends StatelessWidget {
  const _Failed({required this.import, required this.busy, required this.onRetry});

  final VideoImport import;
  final bool busy;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: Sunset.coralTint, borderRadius: BorderRadius.circular(22)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'לא הצלחנו לקרוא את הקישור',
          style: TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w800, fontSize: 17),
        ),
        if (import.error != null) ...[const SizedBox(height: 6), Text(import.error!, style: const TextStyle(color: Sunset.coralInk))],
        const SizedBox(height: 14),
        FilledButton(onPressed: busy ? null : onRetry, child: Text(busy ? 'מנסים…' : 'לנסות שוב')),
      ],
    ),
  );
}

class _CandidateTile extends StatelessWidget {
  const _CandidateTile({required this.candidate, required this.chosen, required this.onChanged});

  final Candidate candidate;
  final bool chosen;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = candidate;
    final look = categoryLook(c.category);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: c.accepted ? null : () => onChanged(!chosen),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(backgroundColor: look.bg, foregroundColor: look.fg, child: Icon(look.icon)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.displayName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      Text(
                        [c.category.label, if (c.address != null) c.address!, if (c.lat == null) 'בלי מיקום'].join(' · '),
                        style: const TextStyle(color: Sunset.muted, fontSize: 12),
                      ),
                      if (c.quote != null && c.quote!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          '״${c.quote}״',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                c.accepted
                    ? const Chip(
                        label: Text(
                          'במאגר',
                          style: TextStyle(color: Sunset.mint, fontWeight: FontWeight.w700),
                        ),
                        backgroundColor: Sunset.mintTint,
                        side: BorderSide.none,
                        shape: StadiumBorder(),
                      )
                    : Checkbox(value: chosen, onChanged: (v) => onChanged(v ?? false), activeColor: Sunset.coral),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
