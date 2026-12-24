/// Every video, article or link that mentioned a place. An import's find that was added to the pool
/// (an accepted row of `video_place_candidates`) points at its place, and several finds can point
/// at the same one.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';
import 'offline_cache.dart';
import 'providers.dart';

/// One import that mentioned a place, with what it said about it.
class PlaceSource {
  const PlaceSource({required this.import, this.quotes = const []});

  final VideoImport import;
  final List<String> quotes;
}

/// The trip's sources by place id, oldest first. Read through the offline cache.
final tripSourcesProvider = FutureProvider.autoDispose.family<Map<String, List<PlaceSource>>, String>((ref, tripId) {
  final db = ref.watch(supabaseProvider);
  return readThrough(
    ref,
    user: userIdOf(db),
    key: 'sources-$tripId',
    fetch: () => db
        .from('video_place_candidates')
        .select('place_id, quote, video_imports(${VideoImport.columns})')
        .eq('trip_id', tripId)
        .eq('status', 'accepted')
        .not('place_id', 'is', null)
        .order('created_at'),
    parse: (json) => sourcesByPlace(rowsOf(json, (row) => row)),
  );
});

/// Groups finds by place, then by import: two finds of one video on one place are one source.
Map<String, List<PlaceSource>> sourcesByPlace(List<Map<String, dynamic>> rows) {
  final byPlace = <String, Map<String, PlaceSource>>{};
  for (final row in rows) {
    final from = row['video_imports'];
    if (from == null) continue;
    final import = VideoImport.fromJson(Map<String, dynamic>.from(from as Map));
    final sources = byPlace.putIfAbsent(row['place_id'] as String, () => {});
    final quote = (row['quote'] as String?)?.trim() ?? '';
    final before = sources[import.id]?.quotes ?? const <String>[];
    sources[import.id] = PlaceSource(
      import: import,
      quotes: [...before, if (quote.isNotEmpty && !before.contains(quote)) quote],
    );
  }
  return {for (final MapEntry(:key, :value) in byPlace.entries) key: value.values.toList()};
}

/// The place's own notes. A place added from an import starts with that import's quote as its
/// notes, which its source already shows, so only what was written besides it counts.
String? ownNotes(Place p, List<PlaceSource> sources) {
  final notes = p.notes?.trim() ?? '';
  for (final q in sources.expand((s) => s.quotes)) {
    if (notes == q) return null;
    if (notes.startsWith('$q\n')) return notes.substring(q.length).trim();
  }
  return notes.isEmpty ? null : notes;
}

/// The platform a link belongs to, as the web app's import names it.
String platformOfLink(String url) {
  final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
  bool on(String domain) => host == domain || host.endsWith('.$domain');
  if (on('tiktok.com')) return 'tiktok';
  if (on('instagram.com')) return 'instagram';
  return 'article';
}
