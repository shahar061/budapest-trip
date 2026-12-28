import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/expenses.dart';
import '../data/models.dart';
import '../theme.dart';

const _faceColors = [
  (bg: Sunset.violet, fg: Colors.white),
  (bg: Sunset.coralInk, fg: Colors.white),
  (bg: Sunset.sun, fg: Sunset.ink),
  (bg: Sunset.mint, fg: Colors.white),
];

/// A traveler's initial in a circle, colored by the order they joined.
class TravelerFace extends StatelessWidget {
  const TravelerFace({super.key, required this.name, required this.index, this.size = 48, this.ring});

  final String? name;
  final int index;
  final double size;
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final color = _faceColors[index % _faceColors.length];
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.bg,
          shape: BoxShape.circle,
          border: ring == null ? null : Border.all(color: ring!, width: 2),
        ),
        child: Text(
          name?.characters.first.toUpperCase() ?? '?',
          textScaler: TextScaler.noScaling,
          style: TextStyle(color: color.fg, fontSize: size * 0.42, height: 1.1, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// The travelers' faces, how many they are, and a plus: opens the travelers screen. Up to three
/// faces, then "+N".
class TravelersRow extends ConsumerWidget {
  const TravelersRow({super.key, required this.tripId});

  final String tripId;

  static const _size = 36.0;
  static const _step = 27.0;
  static const _ring = Colors.white;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(membersProvider(tripId)).value ?? const <Member>[];
    final on = [for (final (i, m) in all.indexed) if (m.active) (i, m)];
    if (on.isEmpty) return const SizedBox.shrink();
    final shown = on.length > 3 ? on.take(2) : on;
    final more = on.length - shown.length;
    final l10n = AppLocalizations.of(context);
    Widget round(Widget child) => Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: Sunset.violetTint, shape: BoxShape.circle, border: Border.all(color: _ring, width: 2)),
      child: child,
    );
    final circles = <Widget>[
      for (final (i, m) in shown) TravelerFace(name: m.name, index: i, size: _size, ring: _ring),
      if (more > 0)
        round(
          Text('+$more', textScaler: TextScaler.noScaling, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Sunset.ink)),
        ),
    ];
    return Semantics(
      button: true,
      label: l10n.travelersSee(on.length),
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/t/$tripId/travelers'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: _size + _step * (circles.length - 1),
                  height: _size,
                  child: Stack(
                    children: [
                      for (final (i, c) in circles.indexed) PositionedDirectional(start: i * _step, top: 0, child: c),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.travelersCount(on.length), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
                const SizedBox(width: 8),
                round(const Icon(Icons.add_rounded, size: 20, color: Sunset.violet)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
