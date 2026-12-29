import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../add/add_to_pool_sheet.dart';
import '../add/import_sheet.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../l10n.dart';
import '../place/locate_sheet.dart';
import '../place/place_about.dart';
import '../place/place_actions.dart';
import '../place/place_sheet.dart';
import '../theme.dart';
import '../travelers/added_by.dart';
import '../widgets/account_button.dart';
import '../widgets/add_button.dart';
import '../widgets/async_view.dart';
import '../widgets/category.dart';
import '../widgets/onward_chevron.dart';

/// מאגר: the trip's saved places, filterable by category.
class PoolScreen extends ConsumerStatefulWidget {
  const PoolScreen({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<PoolScreen> createState() => _PoolScreenState();
}

class _PoolScreenState extends ConsumerState<PoolScreen> {
  PlaceCategory? _filter;
  String _query = '';

  /// Applies a new search or filter and shows its results from the top.
  void _show(VoidCallback change) {
    setState(change);
    final scroll = PrimaryScrollController.maybeOf(context);
    if (scroll != null && scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(tripDataProvider(widget.tripId));
    final hidden = ref.watch(hiddenPlacesProvider);
    final about = ref.watch(placeAboutProvider(widget.tripId)).value ?? const {};
    ref.watch(placeWriterProvider(widget.tripId));
    return Scaffold(
      body: AsyncView(
        value: data,
        onRetry: () => ref.invalidate(tripDataProvider(widget.tripId)),
        builder: (data) {
          final all = data.places.where((p) => !hidden.contains(p.id)).toList();
          final categories = PlaceCategory.values.where((c) => all.any((p) => p.category == c)).toList();
          final missing = all.where((p) => !p.hasLocation).toList();
          final q = _query.trim();
          final shown = all
              .where((p) => _filter == null || p.category == _filter)
              .where((p) => q.isEmpty || p.name.contains(q) || (p.address?.contains(q) ?? false))
              .toList();

          // A phone on its side has no room for the title once the keyboard is up.
          final short = MediaQuery.sizeOf(context).height < 480;

          // The header sits outside the scroll view, so the search bar never moves with the results.
          return WithAddButton(
            label: AppLocalizations.of(context).addToPool,
            onPressed: () => showAddToPoolSheet(context, widget.tripId),
            child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 16, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!short) ...[
                      Row(
                        children: [
                          Expanded(child: Text(context.l10n.poolTitle, style: Theme.of(context).textTheme.headlineLarge)),
                          const AccountButton(),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextField(
                      key: const ValueKey('pool-search'),
                      onChanged: (v) => _show(() => _query = v),
                      decoration: InputDecoration(
                        hintText: context.l10n.poolSearch,
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: PillChip(
                              label: context.l10n.poolAll(all.length),
                              selected: _filter == null,
                              onTap: () => _show(() => _filter = null),
                            ),
                          ),
                          for (final c in categories)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: PillChip(
                                label: c.label(context.l10n),
                                selected: _filter == c,
                                onTap: () => _show(() => _filter = c),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList.list(
                        children: [
                          if (missing.isNotEmpty) ...[
                            _MissingBar(
                              count: missing.length,
                              onTap: () => locateMissing(context, tripId: widget.tripId, places: missing),
                            ),
                            const SizedBox(height: 14),
                          ],
                          _ImportHint(onTap: () => showImportSheet(context, widget.tripId)),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, WithAddButton.clearance),
                      sliver: SliverGrid.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 18, // room for the face on each card's edge
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.92,
                        ),
                        itemCount: shown.length,
                        itemBuilder: (context, i) => AddedByMark(
                          tripId: widget.tripId,
                          userId: shown[i].addedBy,
                          child: _PlaceCard(
                            place: shown[i],
                            about: about[shown[i].id],
                            onTap: () => showPlaceSheet(context, tripId: widget.tripId, placeId: shown[i].id),
                            onLongPress: (at) => _menu(context, shown[i], at),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            ),
          );
        },
      ),
    );
  }

  /// The long-press menu on a card.
  Future<void> _menu(BuildContext context, Place place, Offset at) async {
    HapticFeedback.mediumImpact();
    final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(at & const Size(1, 1), Offset.zero & overlay.size),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      items: [
        PopupMenuItem(
          value: 'details',
          child: _MenuRow(icon: Icons.info_outline_rounded, label: context.l10n.homeDetails),
        ),
        PopupMenuItem(
          value: 'day',
          child: _MenuRow(icon: Icons.event_rounded, label: context.l10n.poolPutOnDay),
        ),
        PopupMenuItem(
          value: 'go',
          child: _MenuRow(icon: Icons.near_me_outlined, label: context.l10n.homeNavigate),
        ),
        PopupMenuItem(
          value: 'maps',
          child: _MenuRow(icon: Icons.map_outlined, label: context.l10n.openInMaps),
        ),
        if (!place.hasLocation)
          PopupMenuItem(
            value: 'locate',
            child: _MenuRow(icon: Icons.add_location_alt_outlined, label: context.l10n.poolFindLocation),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'delete',
          child: _MenuRow(icon: Icons.delete_outline_rounded, label: context.l10n.poolDelete, color: Sunset.coralInk),
        ),
      ],
    );
    if (!context.mounted) return;
    final trip = ref.read(tripDataProvider(widget.tripId)).value?.trip;
    switch (choice) {
      case 'details':
        await showPlaceSheet(context, tripId: widget.tripId, placeId: place.id);
      case 'day':
        await addPlaceToDay(context, ref, tripId: widget.tripId, place: place);
      case 'go':
        await openDirections(place, trip);
      case 'maps':
        await openInGoogleMaps(place, trip);
      case 'locate':
        await locatePlace(context, tripId: widget.tripId, place: place);
      case 'delete':
        await deletePlace(context, ref, tripId: widget.tripId, place: place);
    }
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color = Sunset.ink});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 20, color: color),
      const SizedBox(width: 12),
      Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    ],
  );
}

/// "3 places have no location": they don't show on the map until found.
class _MissingBar extends StatelessWidget {
  const _MissingBar({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Sunset.coralTint,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.location_off_rounded, size: 20, color: Sunset.coralInk),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.l10n.poolMissing(count),
                style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              context.l10n.poolFindNow,
              style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w700),
            ),
            const OnwardChevron(color: Sunset.coralInk),
          ],
        ),
      ),
    ),
  );
}

class _ImportHint extends StatelessWidget {
  const _ImportHint({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Sunset.sun,
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Sunset.ink,
              foregroundColor: Sunset.sun,
              child: Icon(Icons.auto_awesome_rounded),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${context.l10n.poolHintTitle}\n',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    TextSpan(text: context.l10n.poolHintBody),
                  ],
                ),
                style: const TextStyle(color: Sunset.ink, height: 1.4),
              ),
            ),
            const OnwardChevron(color: Sunset.ink),
          ],
        ),
      ),
    ),
  );
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place, this.about, required this.onTap, required this.onLongPress});

  final Place place;

  /// Its description, when there is one; the address otherwise.
  final String? about;
  final VoidCallback onTap;
  final ValueChanged<Offset> onLongPress;

  @override
  Widget build(BuildContext context) {
    final (:bg, :fg, :icon) = categoryLook(place.category);
    final badge = switch (place.source) {
      'video' => context.l10n.poolFromVideo,
      'article' => context.l10n.poolFromArticle,
      _ => null,
    };
    return GestureDetector(
      onLongPressStart: (d) => onLongPress(d.globalPosition),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Container(
                  color: bg,
                  child: Stack(
                    children: [
                      Center(child: Icon(icon, color: fg, size: 44)),
                      if (badge != null)
                        PositionedDirectional(
                          top: 10,
                          start: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Sunset.ink, borderRadius: BorderRadius.circular(99)),
                            child: Text(
                              badge,
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    Text(
                      about ?? place.address ?? place.category.label(context.l10n),
                      maxLines: about == null ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Sunset.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
