import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import 'expenses.dart';
import 'models.dart';
import 'offline_cache.dart';
import 'providers.dart';
import 'rates.dart';

/// The trip's stays in date order. Read through the offline cache.
final staysProvider = FutureProvider.autoDispose.family<List<Stay>, String>((ref, tripId) {
  final db = ref.watch(supabaseProvider);
  return readThrough(
    ref,
    user: userIdOf(db),
    key: 'stays-$tripId',
    fetch: () => db.from('stays').select(Stay.columns).eq('trip_id', tripId).order('check_in').order('created_at'),
    parse: (json) => rowsOf(json, Stay.fromJson),
  );
});

final stayActionsProvider = Provider<StayActions>((ref) => StayActions(ref.watch(supabaseProvider), ref.watch(ratesProvider)));

/// What the hotel form fills in.
class StayInput {
  const StayInput({
    required this.name,
    required this.checkIn,
    required this.checkOut,
    this.kind = 'hotel',
    this.stopIndex,
    this.address,
    this.lat,
    this.lng,
    this.checkInTime,
    this.checkOutTime,
    this.confirmation,
    this.provider,
    this.url,
    this.phone,
    this.price,
    this.currency,
    this.payment,
    this.freeCancelUntil,
    this.notes,
  });

  final String kind;
  final String name;
  final int? stopIndex;
  final String? address;
  final double? lat;
  final double? lng;
  final DateTime checkIn;
  final DateTime checkOut;
  final String? checkInTime;
  final String? checkOutTime;
  final String? confirmation;
  final String? provider;
  final String? url;
  final String? phone;
  final double? price;
  final String? currency;
  final StayPayment? payment;
  final DateTime? freeCancelUntil;
  final String? notes;

  static String? _blank(String? s) => s == null || s.trim().isEmpty ? null : s.trim();

  Map<String, dynamic> toRow() => {
    'kind': kind,
    'name': name.trim(),
    'stop_index': stopIndex,
    'address': _blank(address),
    'lat': lat,
    'lng': lng,
    'check_in': isoDay(checkIn),
    'check_out': isoDay(checkOut),
    'check_in_time': _blank(checkInTime),
    'check_out_time': _blank(checkOutTime),
    'confirmation': _blank(confirmation),
    'provider': _blank(provider),
    'url': _blank(url),
    'phone': _blank(phone),
    // The table wants both or neither.
    'price': price != null && currency != null ? price : null,
    'currency': price != null && currency != null ? currency : null,
    'payment': payment?.db,
    'free_cancel_until': freeCancelUntil == null ? null : isoDay(freeCancelUntil!),
    'notes': _blank(notes),
  };

  /// The stay's row back as form input, with the payment changed.
  factory StayInput.of(Stay s, {StayPayment? payment}) => StayInput(
    kind: s.kind,
    name: s.name,
    stopIndex: s.stopIndex,
    address: s.address,
    lat: s.lat,
    lng: s.lng,
    checkIn: s.checkIn,
    checkOut: s.checkOut,
    checkInTime: s.checkInTime,
    checkOutTime: s.checkOutTime,
    confirmation: s.confirmation,
    provider: s.provider,
    url: s.url,
    phone: s.phone,
    price: s.price,
    currency: s.currency,
    payment: payment ?? s.payment,
    freeCancelUntil: s.freeCancelUntil,
    notes: s.notes,
  );
}

/// Writes to `stays` with the user's own client, as the web app's stays tab does.
class StayActions {
  const StayActions(this._db, this._rates);

  final SupabaseClient _db;
  final Rates _rates;

  /// Adds the stay, or updates [id]. A paid hotel with a price gets its lodging expense,
  /// described in the language of [l10n].
  Future<Stay> save(AppLocalizations l10n, String tripId, StayInput input, {String? id}) async {
    final row = input.toRow();
    final saved = Stay.fromJson(
      id == null
          ? await _db.from('stays').insert({'trip_id': tripId, ...row}).select(Stay.columns).single()
          : await _db.from('stays').update(row).eq('id', id).select(Stay.columns).single(),
    );
    await _syncExpense(l10n, tripId, saved);
    return saved;
  }

  /// A night on a flight, train or bus: covers the night without being a hotel.
  Future<void> addTransitNight(String tripId, DateTime night, {required String name}) => _db.from('stays').insert({
    'trip_id': tripId,
    'kind': 'transit',
    'name': name,
    'check_in': isoDay(night),
    'check_out': isoDay(DateTime(night.year, night.month, night.day + 1)),
  });

  /// The hotel's expense and documents stay (their link is cleared by the database).
  Future<void> delete(Stay stay) => _db.from('stays').delete().eq('id', stay.id);

  /// Keeps one lodging expense per paid hotel, as the web app does: created when a hotel with a
  /// price is saved as paid, its amount kept in step when the price changes, never deleted.
  /// Runs only after a save on this phone, so two phones never both create it.
  Future<void> _syncExpense(AppLocalizations l10n, String tripId, Stay s) async {
    final me = _db.auth.currentUser?.id;
    final price = s.price;
    final currency = s.currency;
    if (me == null || !s.isHotel || s.payment != StayPayment.paid || price == null || currency == null) return;
    final trip = Trip.fromJson(await _db.from('trips').select(Trip.columns).eq('id', tripId).single());
    final existing = await _db.from('expenses').select(Expense.columns).eq('stay_id', s.id).maybeSingle();
    final rate = await _rates.rateToHome(currency, trip.homeCurrency, s.checkIn);
    if (rate == null) throw ExpenseException((l10n) => l10n.errStayNoRate);
    if (existing == null) {
      final description = '${s.name} · ${l10n.nightsCount(s.nights)}';
      await _db.from('expenses').insert({
        'trip_id': tripId,
        'amount': price,
        'currency': currency,
        'rate_to_home': rate,
        'category': ExpenseCategory.lodging.name,
        'description': description.length > 300 ? description.substring(0, 300) : description,
        'paid_by': me,
        'spent_on': isoDay(s.checkIn),
        'is_shared': true,
        'stay_id': s.id,
      });
    } else {
      final e = Expense.fromJson(existing);
      if (e.amount == price && e.currency == currency) return;
      await _db
          .from('expenses')
          .update({'amount': price, 'currency': currency, if (e.currency != currency) 'rate_to_home': rate})
          .eq('id', e.id);
    }
  }
}
