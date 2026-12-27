import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/maps_link.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../data/errors.dart';
import '../data/web_api.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/category.dart';
import 'mini_map.dart';

/// Where a place is: search by name (the same search as "new place", HERE), a
/// Google Maps link, or a pin dragged on the map. Resolves to true when a location was saved.
Future<bool> locatePlace(BuildContext context, {required String tripId, required Place place}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      // Over the bottom bar, not under it.
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Sunset.ground,
      builder: (_) => _LocateSheet(tripId: tripId, place: place),
    ) ??
    false;

class _LocateSheet extends ConsumerStatefulWidget {
  const _LocateSheet({required this.tripId, required this.place});

  final String tripId;
  final Place place;

  @override
  ConsumerState<_LocateSheet> createState() => _LocateSheetState();
}

class _LocateSheetState extends ConsumerState<_LocateSheet> {
  late final _query = TextEditingController(text: widget.place.name);
  List<PlaceMatch>? _results;
  PlaceMatch? _picked;
  bool _searching = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // The place's own name is usually enough: search right away.
    WidgetsBinding.instance.addPostFrameCallback((_) => _search());
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _query.text.trim();
    if (q.length < 2) return;
    setState(() {
      _searching = true;
      _error = null;
      _picked = null;
    });
    final api = ref.read(webApiProvider);
    try {
      if (isWebLink(q)) {
        final p = await api.resolveMapsLink(widget.tripId, q);
        if (!mounted) return;
        final m = PlaceMatch(name: p.name ?? widget.place.name, lat: p.lat, lng: p.lng);
        setState(() {
          _results = [m];
          _picked = m;
        });
      } else {
        final results = await api.searchPlaces(widget.tripId, q);
        if (!mounted) return;
        setState(() {
          _results = results;
          _picked = results.firstOrNull;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e, context.l10n));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _save(double lat, double lng, String? address) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(tripActionsProvider).setLocation(widget.place.id, lat: lat, lng: lng, address: address);
      ref.invalidate(tripDataProvider(widget.tripId));
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _onMap() async {
    final trip = ref.read(tripDataProvider(widget.tripId)).value?.trip;
    final p = widget.place;
    final start = _picked != null
        ? (lat: _picked!.lat, lng: _picked!.lng)
        : p.hasLocation
        ? (lat: p.lat!, lng: p.lng!)
        : (lat: trip?.lat ?? 47.4979, lng: trip?.lng ?? 19.0402);
    final point = await pickPointOnMap(context, lat: start.lat, lng: start.lng);
    if (point == null || !mounted) return;
    await _save(point.latitude, point.longitude, null);
  }

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    final results = _results;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.locateTitle(widget.place.name), style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 14),
            TextField(
              controller: _query,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: fieldDecoration(
                context.l10n.placeNameOrLink,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                      )
                    : IconButton(tooltip: context.l10n.search, icon: const Icon(Icons.arrow_forward_rounded), onPressed: _search),
              ),
            ),
            if (results != null) ...[
              const SizedBox(height: 12),
              if (results.isEmpty)
                Text(
                  context.l10n.locateNone,
                  style: const TextStyle(color: Sunset.muted),
                )
              else
                Material(
                  color: Colors.white,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(18),
                  child: Column(
                    children: [
                      for (final (i, m) in results.take(5).indexed) ...[
                        if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16, color: Sunset.ground),
                        ListTile(
                          selected: identical(m, picked),
                          selectedTileColor: Sunset.mintTint,
                          selectedColor: Sunset.ink,
                          leading: CircleAvatar(
                            backgroundColor: identical(m, picked) ? Sunset.mint : Sunset.coralTint,
                            foregroundColor: identical(m, picked) ? Colors.white : Sunset.coralInk,
                            child: Icon(identical(m, picked) ? Icons.check_rounded : Icons.place_rounded),
                          ),
                          title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: m.address == null
                              ? null
                              : Text(m.address!, maxLines: 1, overflow: TextOverflow.ellipsis),
                          onTap: () => setState(() => _picked = m),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
            if (picked != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 140,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: KeyedSubtree(
                          key: ValueKey(picked),
                          child: ref.watch(miniMapProvider)(picked.lat, picked.lng),
                        ),
                      ),
                      const IgnorePointer(child: Center(child: CenterPin())),
                    ],
                  ),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving || picked == null ? null : () => _save(picked.lat, picked.lng, picked.address),
              child: Text(_saving ? context.l10n.saving : context.l10n.locateSave),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _saving ? null : _onMap,
              icon: const Icon(Icons.pin_drop_rounded),
              label: Text(context.l10n.locateMark),
            ),
          ],
        ),
      ),
    );
  }
}

/// Looks up every place that has no location, then lets the user check the matches before saving.
Future<void> locateMissing(BuildContext context, {required String tripId, required List<Place> places}) =>
    showModalBottomSheet<void>(
      context: context,
      // Over the bottom bar, not under it.
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Sunset.ground,
      builder: (_) => _BatchSheet(tripId: tripId, places: places.take(_maxBatch).toList()),
    );

/// Each lookup is one search against the shared monthly cap, so one run stays small.
const _maxBatch = 20;

class _BatchSheet extends ConsumerStatefulWidget {
  const _BatchSheet({required this.tripId, required this.places});

  final String tripId;
  final List<Place> places;

  @override
  ConsumerState<_BatchSheet> createState() => _BatchSheetState();
}

class _BatchSheetState extends ConsumerState<_BatchSheet> {
  /// Each place's top match; null once looked up with nothing found. Missing: not looked up yet.
  final _found = <String, PlaceMatch?>{};
  final _chosen = <String>{};
  final _done = <String>{};
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _lookUp();
  }

  Future<void> _lookUp() async {
    final api = ref.read(webApiProvider);
    for (final p in widget.places) {
      if (!mounted) return;
      PlaceMatch? m;
      try {
        m = (await api.searchPlaces(widget.tripId, p.name)).firstOrNull;
      } on WebApiException catch (e) {
        if (e.isSearchLimit) {
          if (!mounted) return;
          // The rest would be refused too. What was found can still be saved.
          setState(() {
            for (final rest in widget.places) {
              _found.putIfAbsent(rest.id, () => null);
            }
            _error = errorText(e, context.l10n);
          });
          return;
        }
        m = null;
      } catch (_) {
        m = null;
      }
      if (!mounted) return;
      setState(() {
        _found[p.id] = m;
        if (m != null) _chosen.add(p.id);
      });
    }
  }

  Future<void> _manual(Place p) async {
    final saved = await locatePlace(context, tripId: widget.tripId, place: p);
    if (saved && mounted) {
      setState(() {
        _done.add(p.id);
        _chosen.remove(p.id);
      });
    }
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final actions = ref.read(tripActionsProvider);
    try {
      for (final id in _chosen) {
        final m = _found[id]!;
        await actions.setLocation(id, lat: m.lat, lng: m.lng, address: m.address);
      }
      ref.invalidate(tripDataProvider(widget.tripId));
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      ref.invalidate(tripDataProvider(widget.tripId));
      if (mounted) setState(() => _error = context.l10n.locatePartFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.places.length;
    final looked = _found.length;
    final hits = _found.values.where((m) => m != null).length;
    final busy = looked < total;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            busy ? context.l10n.locateLooking(looked, total) : context.l10n.locateFound(hits, total),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(context.l10n.locateCheck, style: const TextStyle(color: Sunset.muted)),
          const SizedBox(height: 12),
          for (final p in widget.places) ...[
            _BatchRow(
              place: p,
              lookedUp: _found.containsKey(p.id),
              match: _found[p.id],
              chosen: _chosen.contains(p.id),
              done: _done.contains(p.id),
              onToggle: () => setState(() => _chosen.contains(p.id) ? _chosen.remove(p.id) : _chosen.add(p.id)),
              onManual: () => _manual(p),
            ),
            const SizedBox(height: 8),
          ],
          if (_error != null) ...[
            const SizedBox(height: 4),
            Text(
              _error!,
              style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 10),
          FilledButton(
            onPressed: _saving || _chosen.isEmpty ? null : _save,
            child: Text(
              _saving
                  ? context.l10n.saving
                  : _chosen.isEmpty
                  ? context.l10n.locateNothing
                  : context.l10n.locateSaveCount(_chosen.length),
            ),
          ),
        ],
      ),
    );
  }
}

class _BatchRow extends StatelessWidget {
  const _BatchRow({
    required this.place,
    required this.lookedUp,
    required this.match,
    required this.chosen,
    required this.done,
    required this.onToggle,
    required this.onManual,
  });

  final Place place;
  final bool lookedUp;
  final PlaceMatch? match;
  final bool chosen;
  final bool done;
  final VoidCallback onToggle;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final m = match;
    final Widget lead;
    final String sub;
    var subColor = Sunset.muted;
    if (done) {
      lead = const Icon(Icons.check_circle_rounded, color: Sunset.mint);
      sub = context.l10n.locateSaved;
    } else if (!lookedUp) {
      lead = const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5));
      sub = context.l10n.locateSearching;
    } else if (m == null) {
      lead = const Icon(Icons.location_off_rounded, color: Sunset.coralInk);
      sub = context.l10n.locateNotFound;
      subColor = Sunset.coralInk;
    } else {
      lead = Checkbox(value: chosen, onChanged: (_) => onToggle(), activeColor: Sunset.violet);
      sub = [m.name, m.address].nonNulls.join(' · ');
    }
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: m != null && !done ? onToggle : null,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 8),
          child: Row(
            children: [
              SizedBox(width: 44, child: Center(child: lead)),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: subColor),
                    ),
                  ],
                ),
              ),
              if (lookedUp && !done) TextButton(onPressed: onManual, child: Text(m == null ? context.l10n.locateManual : context.l10n.other)),
            ],
          ),
        ),
      ),
    );
  }
}
