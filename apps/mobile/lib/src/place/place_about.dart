import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/offline_cache.dart';
import '../data/providers.dart';
import '../data/web_api.dart';
import '../imports/ai_permission.dart';
import '../l10n.dart';
import '../settings/language.dart' show l10nProvider;
import '../theme.dart';

/// What each place in the pool is, by place id, in the app's language. The text is null for a place
/// the AI was asked about and doesn't know; places nobody asked about yet are missing.
final placeAboutProvider = FutureProvider.autoDispose.family<Map<String, String?>, String>((ref, tripId) async {
  final db = ref.watch(supabaseProvider);
  final language = ref.watch(l10nProvider).localeName;
  // The database forgets the text of a place that was renamed or got another address, so read again.
  await ref.watch(
    tripDataProvider(tripId).selectAsync((d) => [for (final p in d.places) '${p.id}|${p.name}|${p.address}|${p.category.name}'].join('\n')),
  );
  return readThrough(
    ref,
    user: userIdOf(db),
    key: 'about-$language-$tripId',
    fetch: () => db.from('place_about').select('place_id, about').eq('trip_id', tripId).eq('locale', language),
    parse: (json) => {for (final row in json as List) (row as Map)['place_id'] as String: row['about'] as String?},
  );
}, retry: (_, _) => null);

/// Has the server describe the pool's new places while a screen that shows them is open, if the
/// person agreed to it. True while it is writing. Quiet when it fails: the pool works without it,
/// and the next visit tries again.
final placeWriterProvider = FutureProvider.autoDispose.family<void, String>((ref, tripId) async {
  if (!await ref.watch(aiPlacesPermissionProvider.future)) return;
  final about = await ref.watch(placeAboutProvider(tripId).future);
  final places = await ref.watch(tripDataProvider(tripId).selectAsync((d) => d.places.map((p) => p.id).join(',')));
  if (places.isEmpty || places.split(',').every(about.containsKey)) return;
  final result = await ref.read(webApiProvider).describePlaces(tripId, ref.read(l10nProvider).localeName);
  // Reads the new texts, which runs this again for the places that are left.
  if (result.handled > 0 && ref.mounted) ref.invalidate(placeAboutProvider(tripId));
}, retry: (_, _) => null);

/// "About the place" in its details: the description, or an offer to have them written.
class PlaceAboutCard extends ConsumerWidget {
  const PlaceAboutCard({super.key, required this.tripId, required this.placeId});

  final String tripId;
  final String placeId;

  Future<void> _allow(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    if (!await showAiPermissionSheet(context, allow: l10n.aiPlacesAllow, places: true) || !context.mounted) return;
    try {
      await ref.read(aiPlacesPermissionProvider.notifier).set(true);
    } on WebApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.text(l10n))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final read = ref.watch(placeAboutProvider(tripId));
    final allowed = ref.watch(aiPlacesPermissionProvider).value;
    final writing = ref.watch(placeWriterProvider(tripId)).isLoading;
    final about = read.value;
    if (about == null) return const SizedBox.shrink();
    final text = about[placeId];

    final Widget body;
    if (text != null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.placeAbout, style: const TextStyle(fontSize: 12, color: Sunset.muted)),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontSize: 15, height: 1.45)),
          const SizedBox(height: 6),
          Text(context.l10n.placeAboutByAi, style: const TextStyle(fontSize: 12, color: Sunset.muted)),
        ],
      );
    } else if (about.containsKey(placeId)) {
      return const SizedBox.shrink();
    } else if (allowed == false) {
      body = Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () => _allow(context, ref),
          style: TextButton.styleFrom(foregroundColor: const Color(0xFF5A17C9), padding: EdgeInsets.zero),
          icon: const Icon(Icons.auto_awesome_rounded, size: 18),
          label: Text(context.l10n.placeAboutOffer),
        ),
      );
    } else if (allowed == true && writing) {
      body = const LinearProgressIndicator(minHeight: 3);
    } else {
      return const SizedBox.shrink();
    }
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: text == null ? 4 : 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: body,
    );
  }
}
