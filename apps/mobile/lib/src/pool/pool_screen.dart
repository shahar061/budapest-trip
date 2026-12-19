import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../theme.dart';
import '../widgets/async_view.dart';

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

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(tripDataProvider(widget.tripId));
    return Scaffold(
      body: AsyncView(
        value: data,
        onRetry: () => ref.invalidate(tripDataProvider(widget.tripId)),
        builder: (data) {
          final categories = PlaceCategory.values.where((c) => data.places.any((p) => p.category == c)).toList();
          final q = _query.trim();
          final shown = data.places
              .where((p) => _filter == null || p.category == _filter)
              .where((p) => q.isEmpty || p.name.contains(q) || (p.address?.contains(q) ?? false))
              .toList();

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 16, 20, 0),
                sliver: SliverList.list(
                  children: [
                    Text('המאגר שלנו', style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 14),
                    TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'חיפוש במאגר',
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _Chip(label: 'הכל ${data.places.length}', selected: _filter == null, onTap: () => setState(() => _filter = null)),
                          for (final c in categories)
                            _Chip(label: c.label, selected: _filter == c, onTap: () => setState(() => _filter = c)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _ShareHint(),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 130),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.92,
                  ),
                  itemCount: shown.length,
                  itemBuilder: (context, i) => _PlaceCard(place: shown[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onTap(),
          showCheckmark: false,
          selectedColor: Sunset.ink,
          backgroundColor: Colors.white,
          side: BorderSide.none,
          shape: const StadiumBorder(),
          labelStyle: TextStyle(fontWeight: FontWeight.w600, color: selected ? Colors.white : Sunset.ink),
        ),
      );
}

class _ShareHint extends StatelessWidget {
  const _ShareHint();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Sunset.sun, borderRadius: BorderRadius.circular(22)),
        child: const Row(
          children: [
            CircleAvatar(backgroundColor: Sunset.ink, foregroundColor: Sunset.sun, child: Icon(Icons.ios_share_rounded)),
            SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: 'ראיתם סרטון טוב?\n', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  TextSpan(text: 'בקרוב: שיתוף מטיקטוק או מאינסטגרם ישר לכאן'),
                ]),
                style: TextStyle(color: Sunset.ink, height: 1.4),
              ),
            ),
          ],
        ),
      );
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place});

  final Place place;

  static const _looks = {
    PlaceCategory.food: (Sunset.coral, Colors.white, Icons.restaurant_rounded),
    PlaceCategory.baths: (Sunset.violet, Colors.white, Icons.hot_tub_rounded),
    PlaceCategory.sight: (Sunset.violet, Colors.white, Icons.account_balance_rounded),
    PlaceCategory.market: (Sunset.sun, Sunset.ink, Icons.storefront_rounded),
    PlaceCategory.shopping: (Sunset.sun, Sunset.ink, Icons.shopping_bag_rounded),
    PlaceCategory.nightlife: (Sunset.ink, Sunset.sun, Icons.local_bar_rounded),
    PlaceCategory.other: (Sunset.coralTint, Sunset.coralInk, Icons.place_rounded),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = _looks[place.category]!;
    final badge = switch (place.source) {
      'video' => 'מסרטון',
      'article' => 'מכתבה',
      _ => null,
    };
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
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
                        child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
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
                Text(place.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                Text(
                  place.address ?? place.category.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Sunset.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
