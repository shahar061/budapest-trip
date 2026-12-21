import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// The trip header's photo (`trips.cover_photo`): an Unsplash photo of the first city, with the
/// credit Unsplash asks apps to show.
class CoverPhoto {
  const CoverPhoto({
    required this.id,
    required this.url,
    required this.author,
    required this.authorUrl,
    required this.link,
    this.color,
  });

  static CoverPhoto? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'],
        url = json['url'],
        author = json['author'],
        authorUrl = json['authorUrl'],
        link = json['link'];
    if (id is! String || url is! String || author is! String || authorUrl is! String || link is! String) return null;
    return CoverPhoto(
      id: id,
      url: url,
      author: author,
      authorUrl: authorUrl,
      link: link,
      color: json['color'] as String?,
    );
  }

  final String id;
  final String url;
  final String author;

  /// The photographer's and the photo's Unsplash pages.
  final String authorUrl;
  final String link;

  /// The photo's average color, "#d9d9d9", shown while it loads.
  final String? color;
}

/// The trip's header photo. A trip without one asks the server to pick it the first time (once per
/// trip: the server keeps it on the trip). Null when there is none or it can't be had right now,
/// offline included: the header is then plain violet.
final coverPhotoProvider = FutureProvider.autoDispose.family<CoverPhoto?, String>((ref, tripId) async {
  final db = ref.watch(supabaseProvider);
  try {
    final row = await db.from('trips').select('cover_photo').eq('id', tripId).single();
    final stored = CoverPhoto.fromJson(row['cover_photo']);
    if (stored != null) return stored;
    return CoverPhoto.fromJson(await ref.read(webApiProvider).pickCover(tripId));
  } catch (_) {
    return null;
  }
});

/// Swaps the header photo for another one. Throws the server's message on failure.
Future<void> pickAnotherCover(WidgetRef ref, String tripId) async {
  await ref.read(webApiProvider).pickCover(tripId, another: true);
  ref.invalidate(coverPhotoProvider(tripId));
}
