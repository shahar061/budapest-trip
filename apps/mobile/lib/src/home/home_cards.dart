import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models.dart';
import '../theme.dart';
import '../widgets/category.dart';
import '../widgets/onward_chevron.dart';

/// הטיול's main card: what is on now, or what to do next.
class BigCard extends StatelessWidget {
  const BigCard({super.key, this.label, required this.title, this.pill, this.subtitle, this.progress, this.footnote, this.actions = const [], this.onTap, this.color = Sunset.violet});

  /// The small line over the title.
  final String? label;
  final String title;

  /// The yellow pill across from the label: time left, or a count.
  final String? pill;
  final String? subtitle;

  /// 0 to 1.
  final double? progress;
  /// Small print under the subtitle: transit data credits.
  final Widget? footnote;
  final List<CardAction> actions;

  /// Opens what the title names.
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(28)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null || pill != null) ...[
          Row(
            children: [
              Expanded(child: Text(label ?? '', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600))),
              if (pill != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(color: Sunset.sun, borderRadius: BorderRadius.circular(99)),
                  child: Text(pill!, style: const TextStyle(color: Sunset.ink, fontSize: 14, fontWeight: FontWeight.w800)),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 25, height: 1.2, fontWeight: FontWeight.w800),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(subtitle!, style: const TextStyle(color: Color(0xEBFFFFFF), fontSize: 14, height: 1.4)),
                    ],
                  ],
                ),
              ),
              if (onTap != null) const Padding(padding: EdgeInsetsDirectional.only(start: 8), child: OnwardChevron(color: Colors.white)),
            ],
          ),
        ),
        ?footnote,
        if (progress != null) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(value: progress, minHeight: 6, color: Sunset.sun, backgroundColor: const Color(0x47FFFFFF)),
          ),
        ],
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (i, a) in actions.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: _BigButton(action: a, primary: i == 0)),
              ],
            ],
          ),
        ],
      ],
    ),
  );
}

class CardAction {
  const CardAction(this.label, this.icon, this.onTap);
  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class _BigButton extends StatelessWidget {
  const _BigButton({required this.action, required this.primary});

  final CardAction action;
  final bool primary;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: primary ? Colors.white : const Color(0x29FFFFFF),
      foregroundColor: primary ? const Color(0xFF5A17C9) : Colors.white,
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      side: primary ? null : const BorderSide(color: Color(0x66FFFFFF)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontFamily: 'Rubik', fontSize: 15, fontWeight: FontWeight.w700),
    ),
    onPressed: action.onTap,
    icon: Icon(action.icon, size: 20),
    label: Text(action.label, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}

/// The credits the transit data's owners ask for, each linking to its page.
class RouteCredits extends StatelessWidget {
  const RouteCredits(this.credits, {super.key, required this.color});

  final List<({String text, String? href})> credits;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Wrap(
      spacing: 8,
      children: [
        for (final c in credits)
          InkWell(
            onTap: c.href == null ? null : () => launchUrl(Uri.parse(c.href!), mode: LaunchMode.externalApplication),
            child: Text(
              c.text,
              style: TextStyle(fontSize: 11, color: color, decoration: c.href == null ? null : TextDecoration.underline, decorationColor: color),
            ),
          ),
      ],
    ),
  );
}

/// A white card, with an optional heading and a link across from it.
class PlainCard extends StatelessWidget {
  const PlainCard({super.key, this.title, this.trailing, this.onTap, required this.children});

  final String? title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 32),
                child: Row(
                  children: [
                    Expanded(child: Text(title!, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
                    ?trailing,
                  ],
                ),
              ),
            ...children,
          ],
        ),
      ),
    ),
  );
}

class CardLink extends StatelessWidget {
  const CardLink(this.label, {super.key, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      foregroundColor: Sunset.violet,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: const Size(44, 36),
      textStyle: const TextStyle(fontFamily: 'Rubik', fontSize: 14, fontWeight: FontWeight.w600),
    ),
    onPressed: onTap,
    child: Text(label),
  );
}

/// The rounded icon square at the start of a row.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.bg = Sunset.violetTint, this.fg = Sunset.violet, this.size = 40});

  final IconData icon;
  final Color bg;
  final Color fg;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
    child: Icon(icon, size: 20, color: fg),
  );
}

/// A row of icon, two lines and something at the end.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.badge, required this.title, this.subtitle, this.strong = false, this.leading, this.trailing, this.onTap});

  final Widget badge;
  final String title;
  final String? subtitle;

  /// Sets the subtitle in coral: a time to leave.
  final bool strong;

  /// Before the icon: a stop's time.
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 10)],
          badge,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(subtitle!, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: strong ? Sunset.coralInk : Sunset.muted, fontWeight: strong ? FontWeight.w600 : null)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}

/// One of the two half-width tiles at the foot of the page.
class HomeTile extends StatelessWidget {
  const HomeTile({super.key, required this.icon, required this.label, required this.value, required this.hint, required this.onTap, this.ltrValue = false});

  final IconData icon;
  final String label;
  final String value;
  final String hint;
  final VoidCallback onTap;

  /// Money: "18,400 Ft" reads left to right in Hebrew too.
  final bool ltrValue;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 17, color: Sunset.muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Sunset.muted)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: ltrValue ? TextDirection.ltr : null,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 1),
            Text(hint, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Sunset.muted)),
          ],
        ),
      ),
    ),
  );
}

/// A stop's icon and colors: its place's category, or the kind of a stop without a place.
Widget stopBadge(TripData data, ItineraryItem item) {
  if (data.place(item.placeId) case final place?) {
    final look = categoryLook(place.category);
    return IconBadge(look.icon, bg: look.bg, fg: look.fg);
  }
  return switch (item.kind) {
    'flight' => const IconBadge(Icons.flight_rounded),
    'lodging' => const IconBadge(Icons.hotel_rounded),
    'transport' => const IconBadge(Icons.directions_transit_rounded),
    _ => const IconBadge(Icons.sticky_note_2_rounded, bg: Color(0xFFFFF0C7), fg: Sunset.ink),
  };
}

IconData docIcon(DocumentKind kind) => switch (kind) {
  DocumentKind.flight => Icons.flight_rounded,
  DocumentKind.lodging => Icons.hotel_rounded,
  DocumentKind.ticket => Icons.confirmation_number_rounded,
  DocumentKind.insurance => Icons.health_and_safety_rounded,
  DocumentKind.passport => Icons.badge_rounded,
  DocumentKind.other => Icons.description_rounded,
};
