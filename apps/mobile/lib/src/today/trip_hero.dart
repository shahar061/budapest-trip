import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/cover.dart';
import '../data/errors.dart';
import '../data/models.dart';
import '../l10n.dart';
import '../theme.dart';
import '../trips/invitation_card.dart';
import '../trips/trip_switcher.dart';
import '../trips/trips_screen.dart';
import '../widgets/account_button.dart';
import 'today_screen.dart';

/// How far the day strip hangs below the photo.
const _stripOverhang = 38.0;
const _stripHeight = 68.0;

/// With each day's weather under its date.
const weatherStripHeight = 100.0;

/// How far הטיול's first card climbs over the photo.
const homeHeroOverlap = 34.0;

/// "Postcard" header of לו״ז: the trip's city photo, edge to edge with rounded bottom corners, with
/// the trip switcher, a new-photo button and the account button on top, the day's title, dates and
/// countdown at its foot, and the day strip resting on its lower edge. Plain violet without a photo.
class TripHero extends ConsumerStatefulWidget {
  const TripHero({
    super.key,
    required this.trip,
    required this.title,
    required this.subtitle,
    required this.now,
    required this.strip,
    this.stripHeight = _stripHeight,
  });

  final Trip trip;

  /// "יום 1 בבודפשט"
  final String title;

  /// The selected day, "יום ב׳ · 28.12".
  final String subtitle;
  final DateTime now;

  /// The day strip, laid over the photo's lower edge.
  final Widget strip;
  final double stripHeight;

  @override
  ConsumerState<TripHero> createState() => _TripHeroState();
}

/// Swapping the trip's photo for another one of the city.
mixin _Shuffle<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool _shuffling = false;

  Future<void> _another(String tripId) async {
    if (_shuffling) return;
    HapticFeedback.selectionClick();
    setState(() => _shuffling = true);
    try {
      await pickAnotherCover(ref, tripId);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(e, context.l10n))));
    } finally {
      if (mounted) setState(() => _shuffling = false);
    }
  }
}

class _TripHeroState extends ConsumerState<TripHero> with _Shuffle {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cover = ref.watch(coverPhotoProvider(widget.trip.id)).value;
    final top = MediaQuery.paddingOf(context).top;
    final photoHeight = top + 270;
    final overhang = _stripOverhang + widget.stripHeight - _stripHeight;
    final upcoming = !widget.now.isAfter(widget.trip.endDate);
    const onPhoto = Colors.white;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: SizedBox(
        height: photoHeight + overhang,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: photoHeight,
              child: _Photo(cover: cover),
            ),
            // Top row: trip switcher, then a new photo and the account.
            PositionedDirectional(
              top: top + 10,
              start: 20,
              end: 20,
              child: Row(
                children: [
                  Expanded(child: _Switcher(trip: widget.trip)),
                  const SizedBox(width: 8),
                  if (cover != null) ...[
                    RoundButton(
                      tooltip: l10n.anotherPhoto,
                      color: const Color(0x38FFFFFF),
                      onPressed: () => _another(widget.trip.id),
                      child: _shuffling
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: onPhoto),
                            )
                          : const Icon(Icons.photo_library_outlined, color: onPhoto, size: 20),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const AccountButton(),
                ],
              ),
            ),
            // Foot of the photo: dates and countdown, the day's title, the day and the credit.
            PositionedDirectional(
              start: 20,
              end: 20,
              bottom: overhang + _stripHeight - 30 + 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Sunset.sun, borderRadius: BorderRadius.circular(12)),
                        child: Text(
                          tripDates(widget.trip),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(color: Sunset.ink, fontSize: 13, fontWeight: FontWeight.w800),
                        ),
                      ),
                      if (upcoming) ...[
                        const SizedBox(width: 8),
                        Text(
                          countdown(l10n, widget.trip, widget.now),
                          style: const TextStyle(color: onPhoto, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: onPhoto, fontSize: 32, height: 1.1, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(widget.subtitle, style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 14)),
                      ),
                      if (cover != null) _Credit(cover: cover, label: l10n.photoCredit),
                    ],
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              start: 20,
              end: 0,
              bottom: _stripOverhang - 30,
              height: widget.stripHeight,
              child: widget.strip,
            ),
          ],
        ),
      ),
    );
  }
}

/// Header of הטיול: the city photo with the trip switcher and the account on top, and the day with
/// the weather now under them. Its text sets its height, so a long title or large type makes the
/// photo taller instead of climbing over the trip's name. The photo reaches [homeHeroOverlap] below
/// this widget's own foot, under the first card.
class HomeHero extends ConsumerWidget {
  const HomeHero({super.key, required this.trip, required this.title, required this.subtitle, this.trailing});

  final Trip trip;
  final String title;
  final String subtitle;

  /// Across from the subtitle: the weather now.
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cover = ref.watch(coverPhotoProvider(trip.id)).value;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(top: 0, left: 0, right: 0, bottom: -homeHeroOverlap, child: _Photo(cover: cover)),
          Padding(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 10, 20, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: _Switcher(trip: trip)),
                    const SizedBox(width: 8),
                    const AccountButton(),
                  ],
                ),
                const SizedBox(height: 44),
                _FittedTitle(title),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(subtitle, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.3, fontWeight: FontWeight.w500)),
                      ),
                      if (trailing case final trailing?) ...[const SizedBox(width: 12), trailing],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The title on one line, from 32 down to 24 points; longer than that, it wraps.
class _FittedTitle extends StatelessWidget {
  const _FittedTitle(this.text);

  final String text;

  static const _style = TextStyle(color: Colors.white, fontSize: 32, height: 1.15, fontWeight: FontWeight.w900);
  static const _smallest = 24.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final inherited = DefaultTextStyle.of(context).style;
      var size = _style.fontSize!;
      bool fits() {
        final painter = TextPainter(
          text: TextSpan(text: text, style: inherited.merge(_style.copyWith(fontSize: size))),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout(maxWidth: box.maxWidth);
        final fits = !painter.didExceedMaxLines;
        painter.dispose();
        return fits;
      }

      while (size > _smallest && !fits()) {
        size--;
      }
      return Text(text, style: _style.copyWith(fontSize: size));
    },
  );
}

/// The photo's credit and the way to change it, at the foot of הטיול. Nothing without a photo.
class CoverFooter extends ConsumerStatefulWidget {
  const CoverFooter({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<CoverFooter> createState() => _CoverFooterState();
}

class _CoverFooterState extends ConsumerState<CoverFooter> with _Shuffle {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cover = ref.watch(coverPhotoProvider(widget.tripId)).value;
    if (cover == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _Credit(cover: cover, label: l10n.photoCredit, color: Sunset.muted),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Sunset.violet,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(44, 44),
              textStyle: const TextStyle(fontFamily: 'Rubik', fontSize: 13, fontWeight: FontWeight.w700),
            ),
            onPressed: () => _another(widget.tripId),
            icon: _shuffling
                ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Sunset.violet))
                : const Icon(Icons.photo_library_outlined, size: 18),
            label: Text(l10n.anotherPhoto),
          ),
        ],
      ),
    );
  }
}

/// The trip's name, which opens the trip switcher.
class _Switcher extends StatelessWidget {
  const _Switcher({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: InvitationDot(
      child: TripNameButton(trip: trip, onPhoto: true, onTap: () => showTripSwitcher(context, current: trip.id)),
    ),
  );
}

/// The city photo with rounded bottom corners, shaded for white text. Violet without a photo.
class _Photo extends StatelessWidget {
  const _Photo({required this.cover});

  final CoverPhoto? cover;

  @override
  Widget build(BuildContext context) {
    final cover = this.cover;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: _parseColor(cover?.color) ?? Sunset.violet),
          if (cover != null)
            Image.network(
              cover.url,
              fit: BoxFit.cover,
              semanticLabel: null,
              excludeFromSemantics: true,
              frameBuilder: (context, child, frame, sync) => AnimatedOpacity(
                opacity: sync || frame != null ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: child,
              ),
              errorBuilder: (_, _, _) => const ColoredBox(color: Sunset.violet),
            ),
          // Keeps the white text readable on any photo: darker at the top (status bar,
          // buttons) and much darker at the foot, where the title sits.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.22, 0.5, 1],
                colors: [Color(0x591B1036), Color(0x001B1036), Color(0x8C1B1036), Color(0xE61B1036)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "צילום: Name / Unsplash", each linking to its Unsplash page, as Unsplash's API terms require.
class _Credit extends StatelessWidget {
  const _Credit({required this.cover, required this.label, this.color = const Color(0xD9FFFFFF)});

  final CoverPhoto cover;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: color, fontSize: 11);
    Widget link(String text, String url) => InkWell(
      onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(decoration: TextDecoration.underline, decorationColor: color.withValues(alpha: 0.6)),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ', style: style),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 120), child: link(cover.author, cover.authorUrl)),
        Text(' / ', style: style),
        link('Unsplash', cover.link),
      ],
    );
  }
}

Color? _parseColor(String? hex) {
  if (hex == null || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
}
