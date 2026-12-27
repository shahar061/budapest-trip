import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../add/import_sheet.dart';
import '../data/models.dart';
import '../data/place_match.dart';
import '../data/place_sources.dart';
import '../data/providers.dart';
import '../data/errors.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/category.dart';
import 'ai_permission.dart';
import 'import_allowance.dart';
import 'join_sheet.dart';

/// Every import of the trip, newest first.
class ImportsScreen extends ConsumerWidget {
  const ImportsScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imports = ref.watch(importsProvider(tripId));
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.moreImports, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Sunset.coral,
        foregroundColor: Colors.white,
        onPressed: () => showImportSheet(context, tripId),
        icon: const Icon(Icons.add_link_rounded),
        label: Text(context.l10n.importNewLink, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          ImportAllowanceBanner(tripId: tripId, padding: const EdgeInsets.fromLTRB(20, 8, 20, 6)),
          Expanded(
            child: AsyncView(
              value: imports,
              onRetry: () => ref.invalidate(importsProvider(tripId)),
              builder: (list) => RefreshIndicator(
                onRefresh: () {
                  ref.invalidate(importAllowanceProvider(tripId));
                  return ref.refresh(importsProvider(tripId).future);
                },
                child: list.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(32),
                        children: [
                          const SizedBox(height: 80),
                          const Icon(Icons.auto_awesome_rounded, size: 48, color: Sunset.sun),
                          const SizedBox(height: 12),
                          Text(
                            context.l10n.importEmpty,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Sunset.muted, height: 1.5),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) =>
                            _ImportRow(import: list[i], onTap: () => context.push('/t/$tripId/imports/${list[i].id}')),
                      ),
              ),
            ),
          ),
        ],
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
      leading: CircleAvatar(
        backgroundColor: Sunset.sun,
        foregroundColor: Sunset.ink,
        child: Icon(_platformIcon(v.platform)),
      ),
      title: Text(
        v.title ?? v.url ?? v.platformLabel(context.l10n),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${v.platformLabel(context.l10n)} · ${DateFormat('d.M HH:mm').format(v.createdAt.toLocal())}'),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
        child: Text(
          v.statusLabel(context.l10n),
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

  /// What the user answered about a find: the pool place it belongs to, or null for a new one.
  /// Finds not in here follow the app's own guess.
  final _answers = <String, String?>{};

  /// The pool place a find will join, or null when it will be added as a new one.
  Place? _joins(Candidate c, TripData? data) {
    if (data == null) return null;
    if (_answers.containsKey(c.id)) return data.place(_answers[c.id]);
    return findCandidateInPool(c, data);
  }

  Future<void> _change(Candidate c, TripData data) async {
    final answer = await showJoinSheet(context, candidate: c, pool: data.places, current: _joins(c, data));
    if (answer == null || !mounted) return;
    setState(() {
      _answers[c.id] = answer.place?.id;
      // Someone who just said where it goes wants it saved.
      _chosen?.add(c.id);
    });
  }

  Future<void> _add(ImportDetail d, Map<String, String> joins) async {
    final chosen = d.candidates.where((c) => _chosen!.contains(c.id) && !c.accepted).toList();
    if (chosen.isEmpty) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      final n = await ref
          .read(tripActionsProvider)
          .addCandidates(tripId: widget.tripId, from: d.import, candidates: chosen, joins: joins);
      HapticFeedback.mediumImpact();
      messenger.showSnackBar(SnackBar(content: Text(_saved(l10n, n.added, n.joined))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    } finally {
      ref.invalidate(tripDataProvider(widget.tripId));
      ref.invalidate(tripSourcesProvider(widget.tripId));
      ref.invalidate(importDetailProvider(widget.importId));
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _saved(AppLocalizations l10n, int added, int joined) {
    if (joined == 0) return l10n.importAdded(added);
    final updated = l10n.importUpdated(joined);
    return added == 0 ? updated : l10n.importUpdatedAndAdded(updated, added);
  }

  static String _saveLabel(AppLocalizations l10n, int added, int joined) {
    if (joined == 0) return l10n.importSaveAdd(added);
    final update = l10n.importSaveUpdate(joined);
    return added == 0 ? update : l10n.importSaveBoth(update, added);
  }

  Future<void> _retry() async {
    setState(() => _busy = true);
    try {
      final api = ref.read(webApiProvider);
      final id = await importWithPermission(context, ref, () => api.retryImport(widget.tripId, widget.importId));
      if (id == null) return;
      ref.invalidate(importDetailProvider(widget.importId));
      ref.invalidate(importsProvider(widget.tripId));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(e, context.l10n))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(importDetailProvider(widget.importId));
    // The pool, to tell which finds are already in it.
    final pool = ref.watch(tripDataProvider(widget.tripId));
    final hidden = ref.watch(hiddenPlacesProvider);
    final data = switch (pool.value) {
      final p? => TripData(
        trip: p.trip,
        places: p.places.where((x) => !hidden.contains(x.id)).toList(),
        items: p.items,
      ),
      null => null,
    };
    // Keep the list fresh behind this screen.
    ref.listen(importDetailProvider(widget.importId), (prev, next) {
      if (prev?.value?.import.status != next.value?.import.status) {
        ref.invalidate(importsProvider(widget.tripId));
        // A failed import is given back.
        ref.invalidate(importAllowanceProvider(widget.tripId));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.moreImports, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: AsyncView(
        value: detail,
        onRetry: () => ref.invalidate(importDetailProvider(widget.importId)),
        builder: (d) {
          final v = d.import;
          final pending = d.candidates.where((c) => !c.accepted).toList();
          if (v.status == 'ready') _chosen ??= {for (final c in pending) c.id};
          final chosen = pending.where((c) => _chosen?.contains(c.id) ?? false).toList();
          final joins = {for (final c in pending) c.id: ?_joins(c, data)};
          final known = pending.where((c) => joins.containsKey(c.id)).toList();
          final fresh = pending.where((c) => !joins.containsKey(c.id)).toList();
          final done = d.candidates.where((c) => c.accepted).toList();
          final joinCount = chosen.where((c) => joins.containsKey(c.id)).length;
          // Without the pool a place that is already in it would be added twice.
          final ready = !pool.isLoading || data != null;

          Widget tile(Candidate c) => _CandidateTile(
            candidate: c,
            chosen: _chosen?.contains(c.id) ?? false,
            joins: c.accepted ? null : joins[c.id],
            onJoin: c.accepted || data == null || data.places.isEmpty ? null : () => _change(c, data),
            onChanged: (on) => setState(() => on ? _chosen!.add(c.id) : _chosen!.remove(c.id)),
          );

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
                      // A finished import's `error` is its caveat: only the caption could be read.
                      if (v.error != null) ...[
                        const _CaptionOnly(),
                        const SizedBox(height: 14),
                      ],
                      if (v.summary != null && v.summary!.isNotEmpty) ...[
                        Text(v.summary!, style: const TextStyle(height: 1.5)),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        d.candidates.isEmpty ? context.l10n.importNoneFound : context.l10n.importFound(d.candidates.length),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      if (!ready)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else ...[
                        if (known.isNotEmpty) ...[
                          _Group(title: context.l10n.importKnown, detail: context.l10n.importKnownHint(known.length)),
                          ...known.map(tile),
                        ],
                        if (fresh.isNotEmpty) ...[
                          if (known.isNotEmpty || done.isNotEmpty)
                            _Group(title: context.l10n.importFresh, detail: '${fresh.length}'),
                          ...fresh.map(tile),
                        ],
                        if (done.isNotEmpty) ...[
                          if (pending.isNotEmpty) _Group(title: context.l10n.importDone, detail: '${done.length}'),
                          ...done.map(tile),
                        ],
                      ],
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
                      onPressed: _busy || !ready || chosen.isEmpty
                          ? null
                          : () => _add(d, {for (final MapEntry(:key, :value) in joins.entries) key: value.id}),
                      child: Text(_busy ? context.l10n.saving : _saveLabel(context.l10n, chosen.length - joinCount, joinCount)),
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
        CircleAvatar(
          backgroundColor: Sunset.sun,
          foregroundColor: Sunset.ink,
          child: Icon(_platformIcon(import.platform)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                import.title ?? import.platformLabel(context.l10n),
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
              if (import.openLabel(context.l10n) case final label?)
                TextButton.icon(
                  onPressed: () => launchUrl(Uri.parse(import.url!), mode: LaunchMode.externalApplication),
                  style: TextButton.styleFrom(
                    foregroundColor: Sunset.violet,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 44),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 17),
                  label: Text(label),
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
          '${import.statusLabel(context.l10n)}…',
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
        Text(
          context.l10n.importWait,
          style: const TextStyle(color: Colors.white, height: 1.4),
        ),
      ],
    ),
  );
}

class _CaptionOnly extends StatelessWidget {
  const _CaptionOnly();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(color: Sunset.sunTint, borderRadius: BorderRadius.circular(18)),
    child: Text(context.l10n.importCaptionOnly, style: const TextStyle(fontWeight: FontWeight.w600, height: 1.4)),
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
        Text(
          context.l10n.importUnreadable,
          style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w800, fontSize: 17),
        ),
        if (import.error != null) ...[
          const SizedBox(height: 6),
          Text(context.l10n.localeName == 'he' ? import.error! : context.l10n.importUnreadableHint, style: const TextStyle(color: Sunset.coralInk)),
        ],
        const SizedBox(height: 14),
        FilledButton(onPressed: busy ? null : onRetry, child: Text(busy ? context.l10n.importRetrying : context.l10n.tryAgain)),
      ],
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(detail, style: const TextStyle(color: Sunset.muted, fontSize: 13)),
        ),
      ],
    ),
  );
}

class _CandidateTile extends StatelessWidget {
  const _CandidateTile({
    required this.candidate,
    required this.chosen,
    required this.onChanged,
    this.joins,
    this.onJoin,
  });

  final Candidate candidate;
  final bool chosen;

  /// The pool place it will join as another source; null when it is a new place.
  final Place? joins;

  /// Opens the choice of which pool place it is.
  final VoidCallback? onJoin;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = candidate;
    final look = categoryLook(c.category);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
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
                          Text(
                            joins == null ? c.displayName : c.name,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                          Text(
                            [
                              c.category.label(context.l10n),
                              if (c.address != null) c.address!,
                              if (c.lat == null) context.l10n.noLocation,
                            ].join(' · '),
                            style: const TextStyle(color: Sunset.muted, fontSize: 12),
                          ),
                          if (c.quote != null && c.quote!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              context.l10n.quoted(c.quote!),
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
                        ? Chip(
                            label: Text(
                              context.l10n.importInPool,
                              style: const TextStyle(color: Sunset.mint, fontWeight: FontWeight.w700),
                            ),
                            backgroundColor: Sunset.mintTint,
                            side: BorderSide.none,
                            shape: const StadiumBorder(),
                          )
                        : Checkbox(value: chosen, onChanged: (v) => onChanged(v ?? false), activeColor: Sunset.coral),
                  ],
                ),
              ),
            ),
            if (joins case final place?)
              _JoinStrip(place: place, onChange: onJoin)
            else if (onJoin != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(onPressed: onJoin, child: Text(context.l10n.importHaveIt)),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Joins ‹place›", under a find that is already in the pool.
class _JoinStrip extends StatelessWidget {
  const _JoinStrip({required this.place, required this.onChange});

  final Place place;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) => Container(
    color: Sunset.mintTint,
    padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
    child: Row(
      children: [
        const Icon(Icons.merge_rounded, size: 18, color: Sunset.mintInk),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: context.l10n.importJoins,
              children: [
                TextSpan(
                  text: place.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            style: const TextStyle(color: Sunset.mintInk, fontSize: 14),
          ),
        ),
        TextButton(onPressed: onChange, child: Text(context.l10n.change)),
      ],
    ),
  );
}
