import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_service.dart';
import 'models.dart';

final supabaseProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

final authServiceProvider = Provider<AuthService>((ref) => AuthService(ref.watch(supabaseProvider)));

/// The trips the user belongs to, newest first. RLS limits rows to the user's own trips.
final tripsProvider = FutureProvider.autoDispose<List<Trip>>((ref) async {
  final rows = await ref.watch(supabaseProvider).from('trips').select(Trip.columns).order('start_date', ascending: false);
  return rows.map(Trip.fromJson).toList();
});

final tripDataProvider = FutureProvider.autoDispose.family<TripData, String>((ref, tripId) async {
  final db = ref.watch(supabaseProvider);
  final (trip, places, items) = await (
    db.from('trips').select(Trip.columns).eq('id', tripId).single(),
    db.from('places').select(Place.columns).eq('trip_id', tripId).order('created_at', ascending: false),
    db.from('itinerary_items').select(ItineraryItem.columns).eq('trip_id', tripId).order('sort_order'),
  ).wait;
  return TripData(
    trip: Trip.fromJson(trip),
    places: places.map(Place.fromJson).toList(),
    items: items.map(ItineraryItem.fromJson).toList(),
  );
});
