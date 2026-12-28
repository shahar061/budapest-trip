import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_service.dart';
import '../settings/language.dart' show l10nProvider;
import 'destinations.dart';
import 'models.dart';
import 'offline_cache.dart';
import 'trip_actions.dart';
import 'web_api.dart';

final supabaseProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

final authServiceProvider = Provider<AuthService>((ref) => AuthService(ref.watch(supabaseProvider)));

/// The trips the user belongs to, newest first. RLS limits rows to the user's own trips.
/// The signed-in user's id; offline copies are kept per user.
String? userIdOf(SupabaseClient db) => db.auth.currentUser?.id;

/// The signed-in user's id, as a provider so screens can be tested without signing in.
final currentUserIdProvider = Provider<String?>((ref) => userIdOf(ref.watch(supabaseProvider)));

/// JSON rows from the cache back into a list of models.
List<T> rowsOf<T>(Object? json, T Function(Map<String, dynamic>) parse) => [
  for (final row in json as List) parse(Map<String, dynamic>.from(row as Map)),
];

final tripsProvider = FutureProvider.autoDispose<List<Trip>>((ref) {
  final db = ref.watch(supabaseProvider);
  return readThrough(
    ref,
    user: userIdOf(db),
    key: 'trips',
    fetch: () => db.from('trips').select(Trip.columns).order('start_date', ascending: false),
    parse: (json) => rowsOf(json, Trip.fromJson),
  );
});

/// The user's deleted trips that can still be restored, latest first (only a trip's creator
/// deletes it, so only they see it here). Not cached for offline: restoring needs a connection.
final deletedTripsProvider = FutureProvider.autoDispose<List<DeletedTrip>>((ref) async {
  final rows = await ref.watch(supabaseProvider).rpc<List<dynamic>>('deleted_trips');
  return rowsOf(rows, DeletedTrip.fromJson);
});

/// The trip, its pool and its schedule. Read through the offline cache, so it opens without signal.
final tripDataProvider = FutureProvider.autoDispose.family<TripData, String>((ref, tripId) {
  final db = ref.watch(supabaseProvider);
  return readThrough(
    ref,
    user: userIdOf(db),
    key: 'trip-$tripId',
    fetch: () async {
      final (trip, places, items) = await (
        db.from('trips').select(Trip.columns).eq('id', tripId).maybeSingle(),
        db.from('places').select(Place.columns).eq('trip_id', tripId).order('created_at', ascending: false),
        db.from('itinerary_items').select(ItineraryItem.columns).eq('trip_id', tripId).order('sort_order'),
      ).wait;
      // Signed out also reads no row, and is not the same as losing the trip.
      if (trip == null) {
        if (db.auth.currentSession == null) throw const AuthException('signed out');
        throw TripGoneException(tripId);
      }
      return {'trip': trip, 'places': places, 'items': items};
    },
    parse: (json) {
      final m = json as Map;
      return TripData(
        trip: Trip.fromJson(Map<String, dynamic>.from(m['trip'] as Map)),
        places: rowsOf(m['places'], Place.fromJson),
        items: rowsOf(m['items'], ItineraryItem.fromJson),
      );
    },
  );
}, retry: (count, error) => error is TripGoneException ? null : ProviderContainer.defaultRetry(count, error));

final webApiProvider = Provider<WebApi>(
  (ref) => WebApi(supabaseToken(ref.watch(supabaseProvider).auth), language: () => ref.read(l10nProvider).localeName),
);

/// City search for the new-trip wizard.
final destinationSearchProvider = Provider<DestinationSearch>((ref) => DestinationSearch());

final tripActionsProvider = Provider<TripActions>((ref) => TripActions(ref.watch(supabaseProvider)));

/// The trip's imports, newest first.
final importsProvider = FutureProvider.autoDispose.family<List<VideoImport>, String>((ref, tripId) async {
  final rows = await ref
      .watch(supabaseProvider)
      .from('video_imports')
      .select(VideoImport.columns)
      .eq('trip_id', tripId)
      .order('created_at', ascending: false)
      .limit(50);
  return rows.map(VideoImport.fromJson).toList();
});

/// One import and the places found in it.
class ImportDetail {
  const ImportDetail(this.import, this.candidates);
  final VideoImport import;
  final List<Candidate> candidates;
}

/// One import, re-read every few seconds until it is ready or failed.
final importDetailProvider = StreamProvider.autoDispose.family<ImportDetail, String>((ref, importId) async* {
  final db = ref.watch(supabaseProvider);
  var alive = true;
  ref.onDispose(() => alive = false);
  while (alive) {
    final (row, candidates) = await (
      db.from('video_imports').select(VideoImport.columns).eq('id', importId).single(),
      db.from('video_place_candidates').select(Candidate.columns).eq('video_id', importId).order('created_at'),
    ).wait;
    final detail = ImportDetail(VideoImport.fromJson(row), candidates.map(Candidate.fromJson).toList());
    yield detail;
    if (detail.import.done) return;
    await Future<void>.delayed(const Duration(seconds: 3));
  }
});

/// The import a place came from, for its "where we found it" card. Null when it is gone.
final sourceImportProvider = FutureProvider.autoDispose.family<VideoImport?, String>((ref, importId) async {
  final row = await ref
      .watch(supabaseProvider)
      .from('video_imports')
      .select(VideoImport.columns)
      .eq('id', importId)
      .maybeSingle();
  return row == null ? null : VideoImport.fromJson(row);
});

/// Places deleted a moment ago whose delete can still be undone: hidden now, removed for real when
/// the undo bar goes away.
class HiddenPlaces extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void hide(String id) => state = {...state, id};
  void show(String id) => state = {...state}..remove(id);
}

final hiddenPlacesProvider = NotifierProvider<HiddenPlaces, Set<String>>(HiddenPlaces.new);

/// The same for stops taken off a day.
final hiddenStopsProvider = NotifierProvider<HiddenPlaces, Set<String>>(HiddenPlaces.new);
