import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/models.dart';
import '../data/place_search.dart';
import '../theme.dart';
import '../widgets/category.dart';

const _shadow = Color(0x331B1036);

/// The search field on top of the map, with the day picker inside it.
class MapSearchBar extends StatelessWidget {
  const MapSearchBar({
    super.key,
    required this.controller,
    required this.searching,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
    required this.days,
    required this.day,
    required this.onDay,
  });

  final TextEditingController controller;

  /// Something is typed: the day button gives way to the clear button.
  final bool searching;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final List<DateTime> days;

  /// The day shown, or null for the whole pool.
  final DateTime? day;
  final ValueChanged<DateTime?> onDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Colors.white,
      elevation: 3,
      shadowColor: _shadow,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('map-search'),
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: l10n.mapSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: InputBorder.none,
                ),
              ),
            ),
            if (searching)
              IconButton(tooltip: l10n.mapClearSearch, icon: const Icon(Icons.close_rounded), onPressed: onClear)
            else
              _DayButton(days: days, day: day, onPick: onDay),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

class _DayButton extends StatelessWidget {
  const _DayButton({required this.days, required this.day, required this.onPick});

  final List<DateTime> days;
  final DateTime? day;
  final ValueChanged<DateTime?> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // 0 is the whole pool, then the days from 1.
    final current = day == null ? 0 : days.indexWhere((d) => sameDay(d, day!)) + 1;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    return Material(
      color: Sunset.coralTint,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: PopupMenuButton<int>(
        tooltip: l10n.mapPickDay,
        initialValue: current,
        position: PopupMenuPosition.under,
        offset: const Offset(0, 8),
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        onSelected: (i) => onPick(i == 0 ? null : days[i - 1]),
        itemBuilder: (context) => [
          for (var i = 0; i <= days.length; i++)
            PopupMenuItem(
              value: i,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      i == 0 ? l10n.mapWholePool : l10n.mapDayDate(i, DateFormat('d.M').format(days[i - 1])),
                      style: TextStyle(
                        fontWeight: i == current ? FontWeight.w700 : FontWeight.w600,
                        color: i == current ? Sunset.coralInk : Sunset.ink,
                      ),
                    ),
                  ),
                  if (i == current) ...[
                    const SizedBox(width: 12),
                    const Icon(Icons.check_rounded, size: 20, color: Sunset.coralInk),
                  ],
                ],
              ),
            ),
        ],
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  current == 0 ? l10n.mapWholePool : l10n.mapDay(current),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: Sunset.coralInk),
                ),
                const SizedBox(width: 2),
                const Icon(Icons.expand_more_rounded, size: 20, color: Sunset.coralInk),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The categories on the map with how many places each has. Several can be on at once; the picked
/// ones come first.
class MapCategoryBar extends StatelessWidget {
  const MapCategoryBar({
    super.key,
    required this.controller,
    required this.counts,
    required this.picked,
    required this.onToggle,
  });

  final ScrollController controller;
  final Map<PlaceCategory, int> counts;
  final Set<PlaceCategory> picked;
  final ValueChanged<PlaceCategory> onToggle;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final c in PlaceCategory.values) if (picked.contains(c)) c,
      for (final c in PlaceCategory.values) if (!picked.contains(c) && counts[c]! > 0) c,
    ];
    return SizedBox(
      height: 44,
      child: ListView(
        controller: controller,
        clipBehavior: Clip.none,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final c in shown)
            Padding(
              key: ValueKey(c),
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: _CategoryChip(category: c, count: counts[c]!, selected: picked.contains(c), onTap: () => onToggle(c)),
            ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category, required this.count, required this.selected, required this.onTap});

  final PlaceCategory category;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? Sunset.ink : Colors.white,
      shape: const StadiumBorder(),
      elevation: 3,
      shadowColor: _shadow,
      child: InkWell(
        key: ValueKey('map-category-${category.name}'),
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 9, end: 14),
          child: Row(
            children: [
              if (selected)
                const SizedBox.square(dimension: 26, child: Icon(Icons.check_rounded, size: 20, color: Colors.white))
              else
                _CategoryDot(category, size: 26),
              const SizedBox(width: 7),
              Text(
                category.label,
                style: TextStyle(fontWeight: FontWeight.w700, color: selected ? Colors.white : Sunset.ink),
              ),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: TextStyle(fontWeight: FontWeight.w600, color: selected ? Colors.white70 : Sunset.muted),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _CategoryDot extends StatelessWidget {
  const _CategoryDot(this.category, {required this.size});

  final PlaceCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final look = categoryLook(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: look.bg, shape: BoxShape.circle),
      child: Icon(look.icon, size: size * 0.6, color: look.fg),
    );
  }
}

/// "14 of 34 places", with the way back to all of them.
class MapFilterCount extends StatelessWidget {
  const MapFilterCount({super.key, required this.shown, required this.total, required this.onClear});

  final int shown;
  final int total;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Colors.white,
      shape: const StadiumBorder(),
      elevation: 3,
      shadowColor: _shadow,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.mapShownCount(shown, total), style: const TextStyle(fontWeight: FontWeight.w700)),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Sunset.coralInk,
                minimumSize: const Size(44, 44),
                textStyle: const TextStyle(fontFamily: 'Rubik', fontWeight: FontWeight.w700),
              ),
              onPressed: onClear,
              child: Text(l10n.mapShowAll),
            ),
          ],
        ),
      ),
    );
  }
}

/// The places that match the search, over the map. Tapping one goes to it.
class MapSearchResults extends StatelessWidget {
  const MapSearchResults({
    super.key,
    required this.data,
    required this.results,
    required this.query,
    required this.onPick,
  });

  final TripData data;
  final List<Place> results;
  final String query;
  final ValueChanged<Place> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: Colors.white,
        elevation: 3,
        shadowColor: _shadow,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: results.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(l10n.mapNoResults, style: const TextStyle(color: Sunset.muted)),
                ),
              )
            : ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: results.length,
                separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFF0E8E6)),
                itemBuilder: (context, i) => _row(l10n, results[i]),
              ),
      ),
    );
  }

  Widget _row(AppLocalizations l10n, Place p) {
    final stop = data.itemsFor(p.id).firstOrNull;
    final day = stop == null ? 0 : data.trip.days.indexWhere((d) => sameDay(d, stop.day)) + 1;
    return InkWell(
      onTap: () => onPick(p),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            _CategoryDot(p.category, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    _marked(p.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [p.address ?? p.category.label, if (!p.hasLocation) l10n.mapNoLocation].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Sunset.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (day > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(color: Sunset.violetTint, borderRadius: BorderRadius.circular(99)),
                child: Text(
                  l10n.mapDay(day),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A17C9)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// The name with the searched letters in color.
  TextSpan _marked(String name) {
    final q = foldText(query.trim());
    final at = foldText(name).indexOf(q);
    if (q.isEmpty || at < 0) return TextSpan(text: name);
    return TextSpan(
      children: [
        TextSpan(text: name.substring(0, at)),
        TextSpan(text: name.substring(at, at + q.length), style: const TextStyle(color: Sunset.coralInk)),
        TextSpan(text: name.substring(at + q.length)),
      ],
    );
  }
}
