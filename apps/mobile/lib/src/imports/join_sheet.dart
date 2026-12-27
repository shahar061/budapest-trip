import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/place_match.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/category.dart';

/// How far a pool place can be and still be offered without searching for it.
const _nearM = 500.0;

/// Asks which pool place a find belongs to. Resolves to the answer, whose place is null when it is
/// a new one, or to null when closed without an answer.
Future<({Place? place})?> showJoinSheet(
  BuildContext context, {
  required Candidate candidate,
  required List<Place> pool,
  Place? current,
}) => showModalBottomSheet<({Place? place})>(
  context: context,
  // Over the bottom bar, not under it.
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  backgroundColor: Sunset.ground,
  builder: (_) => JoinSheet(candidate: candidate, pool: pool, current: current),
);

class JoinSheet extends StatefulWidget {
  const JoinSheet({super.key, required this.candidate, required this.pool, this.current});

  final Candidate candidate;
  final List<Place> pool;
  final Place? current;

  @override
  State<JoinSheet> createState() => _JoinSheetState();
}

class _JoinSheetState extends State<JoinSheet> {
  late Place? _place = widget.current;
  String _query = '';

  double? _meters(Place p) => metersTo(p, widget.candidate.lat, widget.candidate.lng);

  /// Without a search: the suggested place and the nearest ones. With one: every match.
  List<Place> get _shown {
    final near = [...widget.pool]
      ..sort((a, b) => (_meters(a) ?? double.infinity).compareTo(_meters(b) ?? double.infinity));
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      return near
          .where((p) => '${p.name} ${p.address ?? ''} ${p.notes ?? ''}'.toLowerCase().contains(q))
          .take(6)
          .toList();
    }
    final close = near.where((p) => (_meters(p) ?? double.infinity) <= _nearM).take(3).toList();
    // What is chosen always shows, wherever it is.
    return [if (_place case final p? when !close.any((c) => c.id == p.id)) p, ...close];
  }

  String _where(Place p) {
    final m = _meters(p);
    final far = switch (m) {
      null => p.address,
      < 1000 => context.l10n.joinMeters(m.round()),
      _ => context.l10n.joinKm(oneDecimal(context.l10n, m / 1000)),
    };
    return [p.category.label(context.l10n), ?far].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.candidate;
    final shown = _shown;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              children: [
                Text(context.l10n.joinTitle, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  // The isolates keep an English name from reordering the Hebrew around it.
                  ['\u2068${c.name}\u2069', if (c.quote case final quote? when quote.isNotEmpty) context.l10n.quoted(quote)].join(': '),
                  style: const TextStyle(color: Sunset.muted, height: 1.45),
                ),
                const SizedBox(height: 16),
                for (final p in shown)
                  _Option(
                    look: categoryLook(p.category),
                    title: p.name,
                    subtitle: _where(p),
                    selected: _place?.id == p.id,
                    onTap: () => setState(() => _place = p),
                  ),
                if (shown.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _query.trim().isEmpty ? context.l10n.joinNoneNear : context.l10n.joinNoResults,
                      style: const TextStyle(color: Sunset.muted),
                    ),
                  ),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: fieldDecoration(context.l10n.joinSearch, prefixIcon: const Icon(Icons.search_rounded)),
                ),
                const Divider(height: 32, color: Sunset.line),
                _Option(
                  look: categoryLook(PlaceCategory.other),
                  title: context.l10n.joinNone,
                  subtitle: context.l10n.joinAsNew,
                  selected: _place == null,
                  onTap: () => setState(() => _place = null),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: FilledButton(
                onPressed: () => Navigator.pop(context, (place: _place)),
                child: Text(
                  _place == null ? context.l10n.joinAsNew : context.l10n.joinTo(_place!.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.look,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final ({Color bg, Color fg, IconData icon}) look;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: selected ? const BorderSide(color: Sunset.coral, width: 2) : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(backgroundColor: look.bg, foregroundColor: look.fg, child: Icon(look.icon)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      Text(subtitle, style: const TextStyle(color: Sunset.muted, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                  color: selected ? Sunset.coral : Sunset.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
