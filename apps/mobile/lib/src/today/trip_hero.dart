import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/cover.dart';
import '../data/errors.dart';
import '../data/models.dart';
import '../l10n.dart';
import '../theme.dart';
import '../travelers/traveler_faces.dart';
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
const tripHeroOverlap = 34.0;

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
    this.strip,
    this.stripHeight = _stripHeight,
    this.trailing,
    this.height = 270,
    this.showDates = true,
  });

  final Trip trip;

  /// "יום 1 בבודפשט"
  final String title;

  /// The selected day, "יום ב׳ · 28.12".
  final String subtitle;
  final DateTime now;

  /// The day strip, laid over the photo's lower edge.
  /// Null on הטיול, whose first card overlaps the photo's foot instead.
  final Widget? strip;
  final double stripHeight;

  /// Across from the title: the weather now.
  final Widget? trailing;

  /// The photo's height below the status bar.
  final double height;

  /// The dates and countdown over the title.
  final bool showDates;

  @override
  ConsumerState<TripHero> createState() => _TripHeroState();
}

class _TripHeroState extends ConsumerState<TripHero> {
  bool _shuffling = false;

  Future<void> _another() async {
    HapticFeedback.selectionClick();
    setState(() => _shuffling = true);
    try {
      await pickAnotherCover(ref, widget.trip.id);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(e, context.l10n))));
    } finally {
      if (mounted) setState(() => _shuffling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cover = ref.watch(coverPhotoProvider(widget.trip.id)).value;
    final top = MediaQuery.paddingOf(context).top;
    final photoHeight = top + widget.height;
    final overhang = widget.strip == null ? 0.0 : _stripOverhang + widget.stripHeight - _stripHeight;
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
              child: ClipRRect(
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
              ),
            ),
            // Top row: trip switcher, then a new photo and the account.
            PositionedDirectional(
              top: top + 10,
              start: 20,
              end: 20,
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: InvitationDot(
                        child: TripNameButton(
                          trip: widget.trip,
                          onPhoto: true,
                          onTap: () => showTripSwitcher(context, current: widget.trip.id),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (cover != null) ...[
                    RoundButton(
                      tooltip: l10n.anotherPhoto,
                      color: const Color(0x38FFFFFF),
                      onPressed: _shuffling ? () {} : _another,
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
              bottom: widget.strip == null ? tripHeroOverlap + 12 : overhang + _stripHeight - 30 + 14,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.showDates) Row(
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
                            // הטיול counts down in the title itself.
                            if (upcoming && widget.strip != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                countdown(l10n, widget.trip, widget.now),
                                style: const TextStyle(color: onPhoto, fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ],
                        ),
                        if (widget.showDates) const SizedBox(height: 8),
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
                  if (widget.strip == null || widget.trailing != null) ...[
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        // On הטיול only: לו״ז is about the day.
                        if (widget.strip == null) TravelerFaces(tripId: widget.trip.id),
                        ?widget.trailing,
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (widget.strip case final strip?) PositionedDirectional(
              start: 20,
              end: 0,
              bottom: _stripOverhang - 30,
              height: widget.stripHeight,
              child: strip,
            ),
          ],
        ),
      ),
    );
  }
}

/// "צילום: Name / Unsplash", each linking to its Unsplash page, as Unsplash's API terms require.
class _Credit extends StatelessWidget {
  const _Credit({required this.cover, required this.label});

  final CoverPhoto cover;
  final String label;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(color: Color(0xD9FFFFFF), fontSize: 11);
    Widget link(String text, String url) => InkWell(
      onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(decoration: TextDecoration.underline, decorationColor: const Color(0x99FFFFFF)),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ', style: style),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 120), child: link(cover.author, cover.authorUrl)),
        const Text(' / ', style: style),
        link('Unsplash', cover.link),
      ],
    );
  }
}

Color? _parseColor(String? hex) {
  if (hex == null || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
}
