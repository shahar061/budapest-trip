import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

/// Writes to the trip, with the user's own client: RLS allows them only on the user's trips.
class TripActions {
  const TripActions(this._db);

  final SupabaseClient _db;

  /// Saves a place to the pool and, when [day] is given, adds it as that day's last stop.
  Future<Place> addPlace({
    required String tripId,
    required String name,
    required PlaceCategory category,
    String? address,
    double? lat,
    double? lng,
    String? notes,
    String? url,
    DateTime? day,
    double? sortOrder,
  }) async {
    final row = await _db
        .from('places')
        .insert({
          'trip_id': tripId,
          'name': name.trim(),
          'category': category.name,
          'address': _blank(address),
          'lat': lat,
          'lng': lng,
          'notes': _blank(notes),
          'url': _blank(url),
          'source': 'manual',
        })
        .select(Place.columns)
        .single();
    final place = Place.fromJson(row);
    if (day != null) await addToDay(tripId: tripId, placeId: place.id, day: day, sortOrder: sortOrder ?? 1000);
    return place;
  }

  Future<void> addToDay({
    required String tripId,
    required String placeId,
    required DateTime day,
    required double sortOrder,
  }) => _db.from('itinerary_items').insert({
    'trip_id': tripId,
    'day': isoDay(day),
    'sort_order': sortOrder,
    'kind': 'place',
    'place_id': placeId,
  });

  /// Removes a place from the pool. Its stops on the schedule go too: a stop with no title of its
  /// own would be left pointing at nothing (and the database refuses that), while a stop with its
  /// own title just loses the link.
  Future<void> deletePlace(String placeId) async {
    await _db.from('itinerary_items').delete().eq('place_id', placeId).isFilter('title', null);
    await _db.from('places').delete().eq('id', placeId);
  }

  /// Changes a place's name, category or notes.
  Future<void> updatePlace(String placeId, {required String name, required PlaceCategory category, String? notes}) =>
      _db
          .from('places')
          .update({'name': name.trim(), 'category': category.name, 'notes': _blank(notes)})
          .eq('id', placeId);

  /// Sets where a place is. [address] replaces the old one only when given.
  Future<void> setLocation(String placeId, {required double lat, required double lng, String? address}) => _db
      .from('places')
      .update({'lat': lat, 'lng': lng, if (_blank(address) != null) 'address': _blank(address)})
      .eq('id', placeId);

  /// Adds the chosen places found in an import to the pool, as the web app's import screen does.
  /// Returns how many were added.
  Future<int> addCandidates({
    required String tripId,
    required VideoImport from,
    required List<Candidate> candidates,
  }) async {
    var added = 0;
    for (final c in candidates.where((c) => !c.accepted)) {
      final place = await _db
          .from('places')
          .insert({
            'trip_id': tripId,
            'name': c.displayName,
            'category': c.category.name,
            'address': c.address,
            'lat': c.lat,
            'lng': c.lng,
            'notes': c.quote,
            'url': from.url,
            'source': from.isText ? 'article' : 'video',
            'source_video_id': from.id,
          })
          .select('id')
          .single();
      await _db.from('video_place_candidates').update({'status': 'accepted', 'place_id': place['id']}).eq('id', c.id);
      added++;
    }
    return added;
  }

  static String? _blank(String? s) => s == null || s.trim().isEmpty ? null : s.trim();
}
