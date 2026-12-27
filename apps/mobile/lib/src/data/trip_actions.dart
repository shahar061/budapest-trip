import 'package:supabase_flutter/supabase_flutter.dart';

import 'destinations.dart';
import 'models.dart';
import 'place_sources.dart';

/// Writes to the trip, with the user's own client: RLS allows them only on the user's trips.
class TripActions {
  const TripActions(this._db);

  final SupabaseClient _db;

  /// Creates a trip through `create_trip`, as the web's /setup does: the user becomes its first
  /// member. Then invites each email; an invite that fails is skipped, since the trip is saved.
  /// Returns the new trip's id and the emails that could not be invited.
  Future<(String, List<String>)> createTrip({
    required String name,
    required DateTime start,
    required DateTime end,
    required List<Destination> stops,
    required String destination,
    required String localCurrency,
    String homeCurrency = 'ILS',
    List<String> invite = const [],
  }) async {
    final first = stops.first;
    final id = await _db.rpc<String>('create_trip', params: {
      'p_name': name.trim(),
      'p_start': isoDay(start),
      'p_end': isoDay(end),
      'p_destination': destination,
      'p_country_code': first.countryCode,
      'p_lat': first.lat,
      'p_lng': first.lng,
      'p_bbox': unionBox(stops),
      'p_timezone': first.timezone,
      'p_local_currency': localCurrency.toUpperCase(),
      'p_home_currency': homeCurrency.toUpperCase(),
      'p_stops': [for (final s in stops) s.toStop()],
    });
    final failed = <String>[];
    for (final email in invite) {
      try {
        await _db.rpc<void>('invite_to_trip', params: {'p_trip': id, 'p_email': email});
      } catch (_) {
        failed.add(email);
      }
    }
    return (id, failed);
  }

  /// Moves the trip to "Recently deleted" for 30 days. The database allows this only to its creator.
  Future<void> deleteTrip(String tripId) => _db.rpc<void>('delete_trip', params: {'p_trip': tripId});

  /// Brings a deleted trip back for everyone in it.
  Future<void> restoreTrip(String tripId) => _db.rpc<void>('restore_trip', params: {'p_trip': tripId});

  /// Takes the user out of a trip someone else created. The trip stays for everyone else.
  Future<void> leaveTrip(String tripId) => _db.rpc<void>('leave_trip', params: {'p_trip': tripId});

  /// Invites an email. Whoever signs in with it sees the invitation in the app and joins or declines;
  /// inviting again asks again someone who declined. Nothing is emailed.
  Future<void> invite(String tripId, String email) =>
      _db.rpc<void>('invite_to_trip', params: {'p_trip': tripId, 'p_email': email});

  Future<void> cancelInvite(String tripId, String email) =>
      _db.from('trip_invites').delete().eq('trip_id', tripId).eq('email', email);

  /// Ends someone's access. What they added stays. The database allows this only to the organizer.
  Future<void> removeTraveler(String tripId, String userId) =>
      _db.rpc<void>('remove_traveler', params: {'p_trip': tripId, 'p_user': userId});

  /// Right after removing someone, brings them back. Later, or when they left by themselves, invites them.
  Future<void> restoreTraveler(String tripId, String userId) =>
      _db.rpc<void>('restore_traveler', params: {'p_trip': tripId, 'p_user': userId});

  /// Changes a traveler's name on this trip; blank goes back to their account's name.
  Future<void> renameTraveler(String tripId, String userId, String name) =>
      _db.rpc<void>('rename_traveler', params: {'p_trip': tripId, 'p_user': userId, 'p_name': name});

  /// Makes someone else the trip's organizer.
  Future<void> transferTrip(String tripId, String userId) =>
      _db.rpc<void>('transfer_trip', params: {'p_trip': tripId, 'p_user': userId});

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
    String? startTime,
    DayPart? part,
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
    if (day != null) await addToDay(tripId: tripId, placeId: place.id, day: day, sortOrder: sortOrder ?? 1000, startTime: startTime, part: part);
    return place;
  }

  Future<void> addToDay({
    required String tripId,
    required String placeId,
    required DateTime day,
    required double sortOrder,
    String? startTime,
    DayPart? part,
  }) => _db.from('itinerary_items').insert({
    'trip_id': tripId,
    'day': isoDay(day),
    'sort_order': sortOrder,
    'kind': 'place',
    'place_id': placeId,
    'start_time': startTime,
    if (part != null) 'details': {'day_part': part.name},
  });

  /// Adds a free-text note to a day, or changes the note with [id].
  Future<void> saveNote({
    required String tripId,
    String? id,
    required String title,
    required DateTime day,
    required double sortOrder,
    String? startTime,
    int? durationMinutes,
    String? notes,
  }) async {
    final row = {
      'day': isoDay(day),
      'sort_order': sortOrder,
      'title': title.trim(),
      'start_time': startTime,
      'duration_minutes': durationMinutes,
      'notes': _blank(notes),
    };
    final items = _db.from('itinerary_items');
    if (id == null) {
      await items.insert({...row, 'trip_id': tripId, 'kind': 'note'});
    } else {
      await items.update(row).eq('id', id);
    }
  }

  Future<void> deleteNote(String id) => _db.from('itinerary_items').delete().eq('id', id);

  /// Adds several places to a day in one go, each at its sort order. Returns the new stops' ids.
  Future<List<String>> addPlacesToDay({
    required String tripId,
    required List<String> placeIds,
    required DateTime day,
    required List<double> sortOrders,
    String? startTime,
    DayPart? part,
  }) async {
    final rows = await _db.from('itinerary_items').insert([
      for (final (i, id) in placeIds.indexed)
        {
          'trip_id': tripId,
          'day': isoDay(day),
          'sort_order': sortOrders[i],
          'kind': 'place',
          'place_id': id,
          'start_time': startTime,
          if (part != null) 'details': {'day_part': part.name},
        },
    ]).select('id');
    return [for (final r in rows) r['id'] as String];
  }

  /// Sets new times, days or places in the order on several stops. If one of them fails, the ones
  /// already changed get their old values back, so a day never stays half moved.
  Future<void> retimeStops(List<({String id, Map<String, Object?> to, Map<String, Object?> from})> changes) async {
    final items = _db.from('itinerary_items');
    var tried = 0;
    try {
      for (final c in changes) {
        tried++;
        await items.update(c.to).eq('id', c.id);
      }
    } catch (_) {
      for (final c in changes.take(tried)) {
        try {
          await items.update(c.from).eq('id', c.id);
        } catch (_) {} // No connection: the first error is the one to report.
      }
      rethrow;
    }
  }

  /// Takes stops off the schedule. Their places stay in the pool.
  Future<void> removeStops(List<String> ids) => _db.from('itinerary_items').delete().inFilter('id', ids);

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

  /// Adds the chosen places found in an import to the pool. A find in [joins] (by its id) joins that
  /// pool place as another source instead, and the place itself stays as it is.
  Future<({int added, int joined})> addCandidates({
    required String tripId,
    required VideoImport from,
    required List<Candidate> candidates,
    Map<String, String> joins = const {},
  }) async {
    var added = 0, joined = 0;
    for (final c in candidates.where((c) => !c.accepted)) {
      var placeId = joins[c.id];
      if (placeId != null) {
        joined++;
      } else {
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
        placeId = place['id'] as String;
        added++;
      }
      await _db.from('video_place_candidates').update({'status': 'accepted', 'place_id': placeId}).eq('id', c.id);
    }
    return (added: added, joined: joined);
  }

  /// Adds what the user knows about a place that is already in the pool: a [link] that mentions it
  /// becomes one of its sources, and a [note] goes under its notes.
  Future<void> addToPlace({required String tripId, required Place place, String? link, String? note}) async {
    final url = _blank(link), text = _blank(note);
    if (url != null) {
      // A link that was imported before is the same source, not a second one.
      final known = await _db
          .from('video_imports')
          .select('id')
          .eq('trip_id', tripId)
          .eq('url', url)
          .order('created_at')
          .limit(1)
          .maybeSingle();
      final import =
          known ??
          await _db
              .from('video_imports')
              .insert({
                'trip_id': tripId,
                'url': url,
                'platform': platformOfLink(url),
                // Nothing to read in it: the user already said which place it is about.
                'status': 'ready',
                'created_by': _db.auth.currentUser?.id,
              })
              .select('id')
              .single();
      final finds = _db.from('video_place_candidates');
      final linked = await finds.select('id').eq('video_id', import['id'] as String).eq('place_id', place.id).limit(1);
      if (linked.isEmpty) {
        await _db.from('video_place_candidates').insert({
          'video_id': import['id'],
          'trip_id': tripId,
          'name': place.name,
          'category': place.category.name,
          'address': place.address,
          'lat': place.lat,
          'lng': place.lng,
          'status': 'accepted',
          'place_id': place.id,
        });
      }
    }
    if (text != null) {
      // Read again, so a note someone else just wrote is not lost.
      final now = await _db.from('places').select('notes').eq('id', place.id).single();
      final notes = [?_blank(now['notes'] as String?), text].join('\n');
      await _db.from('places').update({'notes': notes}).eq('id', place.id);
    }
  }

  static String? _blank(String? s) => s == null || s.trim().isEmpty ? null : s.trim();
}
