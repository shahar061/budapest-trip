import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/maps_link.dart';
import '../data/models.dart';
import '../data/place_sources.dart';
import '../data/providers.dart';
import '../data/safety.dart';
import '../l10n.dart';
import '../map/map_focus.dart';
import '../safety/report_sheet.dart';
import '../theme.dart';
import '../travelers/added_by.dart';
import '../widgets/category.dart';
import 'locate_sheet.dart';
import 'mini_map.dart';
import 'place_actions.dart';

/// Opens a place's details: where it is, how to get there, where we heard of it, and its actions.
Future<void> showPlaceSheet(BuildContext context, {required String tripId, required String placeId}) =>
    showModalBottomSheet<void>(
      context: context,
      // Over the bottom bar, not under it.
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Sunset.ground,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.86,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scroll) => PlaceSheet(tripId: tripId, placeId: placeId, scroll: scroll),
      ),
    );

/// Opens directions in Google Maps (the app when installed), or a search by name and address.
Future<void> openDirections(Place p, Trip? trip) => launchUrl(
  p.hasLocation ? directionsUri(p.lat!, p.lng!) : placeMapsUri(p, trip),
  mode: LaunchMode.externalApplication,
);

/// The place's page in Google Maps (the app when installed).
Uri placeMapsUri(Place p, Trip? trip) =>
    mapsPlaceUri(name: p.name, address: p.address, city: trip == null ? null : tripCityAt(trip, p.lat, p.lng));

Future<void> openInGoogleMaps(Place p, Trip? trip) =>
    launchUrl(placeMapsUri(p, trip), mode: LaunchMode.externalApplication);

class PlaceSheet extends ConsumerWidget {
  const PlaceSheet({super.key, required this.tripId, required this.placeId, this.scroll});

  final String tripId;
  final String placeId;
  final ScrollController? scroll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(tripDataProvider(tripId)).value;
    final p = data?.place(placeId);
    if (data == null || p == null) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(32), child: Text(context.l10n.placeNotInPool)),
      );
    }
    final look = categoryLook(p.category);
    final stops = data.itemsFor(p.id);
    final sources = _sourcesOf(p, ref);
    final notes = sources == null ? null : ownNotes(p, sources);
    final text = Theme.of(context).textTheme;

    return ListView(
      controller: scroll,
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.paddingOf(context).bottom),
      children: [
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: look.bg, borderRadius: BorderRadius.circular(18)),
              child: Icon(look.icon, color: look.fg, size: 30),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.15)),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _Tag(label: p.category.label(context.l10n), bg: Sunset.coralTint, fg: Sunset.coralInk),
                      for (final s in stops.take(3))
                        _Tag(
                          label: context.l10n.placeOnDay(dayLabel(context.l10n, data.trip, s.day)),
                          bg: Sunset.violetTint,
                          fg: const Color(0xFF5A17C9),
                        ),
                      if (p.price case final price?) _Tag(label: price, bg: Colors.white, fg: Sunset.ink),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        AddedByLine(tripId: tripId, userId: p.addedBy, at: p.addedAt, padding: const EdgeInsets.only(top: 14)),
        if (p.address case final address?) ...[const SizedBox(height: 14), _AddressRow(address: address)],
        const SizedBox(height: 14),
        if (p.hasLocation)
          _MapPreview(
            place: p,
            trip: data.trip,
            onShowOnMap: () => showOnAppMap(context, ref, tripId: tripId, placeId: p.id),
          )
        else
          _NoLocation(
            onFind: () => locatePlace(context, tripId: tripId, place: p),
          ),
        if (!p.hasLocation)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => openInGoogleMaps(p, data.trip),
              icon: const Icon(Icons.map_rounded, size: 20),
              label: Text(context.l10n.placeSearchMaps),
            ),
          ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => openDirections(p, data.trip),
                style: FilledButton.styleFrom(backgroundColor: Sunset.ink, minimumSize: const Size.fromHeight(48)),
                icon: const Icon(Icons.near_me_rounded, color: Sunset.sun, size: 20),
                label: Text(context.l10n.homeNavigate),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => addPlaceToDay(context, ref, tripId: tripId, place: p),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Sunset.ink,
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.event_rounded, size: 20),
                label: Text(context.l10n.poolPutOnDay),
              ),
            ),
          ],
        ),
        if (notes != null) ...[const SizedBox(height: 14), _NotesCard(notes: notes)],
        if (sources != null && sources.isNotEmpty) ...[
          const SizedBox(height: 14),
          _SourcesCard(
            sources: sources,
            others: data.places
                .where((o) => o.id != p.id && o.sourceVideoId != null && o.sourceVideoId == p.sourceVideoId)
                .length,
          ),
        ],
        if (p.url case final url? when !_fromImport(p)) ...[const SizedBox(height: 10), _LinkRow(url: url)],
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Action(
              label: context.l10n.edit,
              icon: Icons.edit_rounded,
              onTap: () => editPlace(context, tripId: tripId, place: p),
            ),
            if (p.hasLocation)
              _Action(
                label: context.l10n.placeFixLocation,
                icon: Icons.edit_location_alt_rounded,
                onTap: () => locatePlace(context, tripId: tripId, place: p),
              ),
            _Action(
              label: context.l10n.delete,
              icon: Icons.delete_outline_rounded,
              danger: true,
              // The sheet closes once the delete is agreed, so the undo bar shows over the pool.
              onTap: () =>
                  deletePlace(context, ref, tripId: tripId, place: p, onConfirmed: () => Navigator.pop(context)),
            ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ReportButton(tripId: tripId, kind: ReportKind.place, itemId: p.id, userId: p.addedBy),
        ),
      ],
    );
  }

  /// Everything that mentioned the place, or null while it is being read. A place whose finds are
  /// gone, or can't be read, still shows the import it was added from.
  List<PlaceSource>? _sourcesOf(Place p, WidgetRef ref) {
    final read = ref.watch(tripSourcesProvider(tripId));
    if (!read.hasValue && !read.hasError) return null;
    final sources = read.value?[p.id] ?? const <PlaceSource>[];
    final id = p.sourceVideoId;
    if (!_fromImport(p) || sources.any((s) => id == null || s.import.id == id)) return sources;
    final import = id == null ? null : ref.watch(sourceImportProvider(id)).value;
    return [
      PlaceSource(
        import:
            import ??
            VideoImport(
              id: id ?? p.id,
              status: 'ready',
              createdAt: DateTime(2000),
              url: p.url,
              platform: p.source == 'article' ? 'article' : (p.url == null ? null : platformOfLink(p.url!)),
            ),
        quotes: [?p.notes],
      ),
      ...sources,
    ];
  }
}

/// Found in a video, an article or pasted text, rather than added by hand or suggested.
bool _fromImport(Place p) => p.sourceVideoId != null || p.source == 'video' || p.source == 'article';

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
    child: Text(
      label,
      style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700),
    ),
  );
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({required this.address});

  final String address;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(Icons.place_outlined, size: 20, color: Sunset.coral),
      const SizedBox(width: 8),
      Expanded(child: SelectableText(address, style: const TextStyle(fontSize: 15))),
      TextButton(
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: address));
          HapticFeedback.selectionClick();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.placeAddressCopied)));
          }
        },
        child: Text(context.l10n.copy),
      ),
    ],
  );
}

class _MapPreview extends ConsumerWidget {
  const _MapPreview({required this.place, required this.trip, required this.onShowOnMap});

  final Place place;
  final Trip trip;

  /// Opens the place on the app's own מפה tab.
  final VoidCallback onShowOnMap;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    button: true,
    label: context.l10n.openInMaps,
    child: GestureDetector(
      onTap: () => openInGoogleMaps(place, trip),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 160,
          child: Stack(
            children: [
              Positioned.fill(child: ref.watch(miniMapProvider)(place.lat!, place.lng!)),
              const IgnorePointer(child: Center(child: CenterPin())),
              PositionedDirectional(
                start: 10,
                end: 10,
                bottom: 10,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _MapButton(label: context.l10n.placeShowOnMap, icon: Icons.place_rounded, onTap: onShowOnMap),
                    _MapButton(label: context.l10n.openInMaps, icon: Icons.map_rounded, onTap: () => openInGoogleMaps(place, trip)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A white button over the map preview.
class _MapButton extends StatelessWidget {
  const _MapButton({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onTap,
    style: FilledButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: Sunset.ink,
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      elevation: 2,
    ),
    icon: Icon(icon, size: 18, color: Sunset.coral),
    label: Text(label),
  );
}

class _NoLocation extends StatelessWidget {
  const _NoLocation({required this.onFind});

  final VoidCallback onFind;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 10, 14),
    decoration: BoxDecoration(color: Sunset.coralTint, borderRadius: BorderRadius.circular(20)),
    child: Row(
      children: [
        const Icon(Icons.location_off_rounded, color: Sunset.coralInk),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            context.l10n.placeNoLocationYet,
            style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600),
          ),
        ),
        FilledButton(
          onPressed: onFind,
          style: FilledButton.styleFrom(
            backgroundColor: Sunset.coral,
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 14),
          ),
          child: Text(context.l10n.poolFindLocation),
        ),
      ],
    ),
  );
}

/// "Where we heard of it": each video, article or pasted text that mentioned the place, what it
/// said, and a link to the original (TikTok and Instagram open in their apps when installed).
class _SourcesCard extends StatelessWidget {
  const _SourcesCard({required this.sources, required this.others});

  final List<PlaceSource> sources;

  /// Other places added from the same import as this one.
  final int others;

  @override
  Widget build(BuildContext context) {
    final only = sources.length == 1 ? sources.single : null;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(context.l10n.placeHeard, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              ),
              if (only == null)
                _Tag(label: context.l10n.placeSources(sources.length), bg: Sunset.violetTint, fg: const Color(0xFF5A17C9)),
            ],
          ),
          for (final (i, s) in sources.indexed) ...[
            if (i > 0) const Divider(height: 1, color: Sunset.violetTint),
            _SourceRow(source: s),
          ],
          // One source has room to say more about itself.
          if (only?.import.summary case final summary? when summary.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 6),
              child: Text(
                summary,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Sunset.muted, fontSize: 13, height: 1.4),
              ),
            ),
          if (only != null && others > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                context.l10n.placeSameSource(others),
                style: const TextStyle(fontSize: 13, color: Sunset.muted),
              ),
            ),
        ],
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.source});

  final PlaceSource source;

  @override
  Widget build(BuildContext context) {
    final import = source.import;
    final url = import.url;
    final (kind, icon, open) = switch (import.platform) {
      'tiktok' => (context.l10n.srcTiktok, Icons.music_note_rounded, context.l10n.srcWatchTiktok),
      'instagram' => (context.l10n.srcInstagram, Icons.camera_alt_rounded, context.l10n.srcWatchInstagram),
      'article' => (context.l10n.srcArticle, Icons.article_rounded, context.l10n.srcReadArticle),
      'text' => (context.l10n.srcPastedText, Icons.notes_rounded, null),
      'upload' => (context.l10n.srcUploadedVideo, Icons.movie_rounded, null),
      _ => (context.l10n.srcLink, Icons.link_rounded, context.l10n.srcOpenLink),
    };
    final title = import.title ?? (import.platform == 'article' && url != null ? Uri.tryParse(url)?.host : null);
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: Sunset.ink, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.white, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title == null ? kind : '$kind · $title',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Sunset.muted, fontSize: 13),
                ),
                for (final q in source.quotes)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(context.l10n.quoted(q), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, height: 1.4)),
                  ),
                if (open != null && url != null)
                  TextButton.icon(
                    onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF5A17C9),
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 44),
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 17),
                    label: Text(open),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.notesLabel, style: const TextStyle(fontSize: 12, color: Sunset.muted)),
        const SizedBox(height: 4),
        Text(notes, style: const TextStyle(fontSize: 15, height: 1.45)),
      ],
    ),
  );
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) => Material(
    color: Sunset.violetTint,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.link_rounded, size: 18, color: Sunset.violet),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                Uri.tryParse(url)?.host ?? url,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Action extends StatelessWidget {
  const _Action({required this.label, required this.icon, required this.onTap, this.danger = false});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) => ActionChip(
    avatar: Icon(icon, size: 18, color: danger ? Sunset.coralInk : Sunset.ink),
    label: Text(label),
    onPressed: onTap,
    backgroundColor: danger ? Sunset.coralTint : Colors.white,
    side: BorderSide.none,
    shape: const StadiumBorder(),
    labelStyle: TextStyle(fontWeight: FontWeight.w600, color: danger ? Sunset.coralInk : Sunset.ink),
  );
}
