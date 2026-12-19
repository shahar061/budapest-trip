import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';
import 'providers.dart';
import 'rates.dart';

final ratesProvider = Provider<Rates>((ref) => Rates());

/// The trip's expenses. RLS limits rows to the user's trips.
final expensesProvider = FutureProvider.autoDispose.family<List<Expense>, String>((ref, tripId) async {
  final rows = await ref.watch(supabaseProvider).from('expenses').select(Expense.columns).eq('trip_id', tripId).order('spent_on');
  return rows.map(Expense.fromJson).toList();
});

/// Who is on the trip, in the order they joined (the web app colors payers by this order).
final membersProvider = FutureProvider.autoDispose.family<List<Member>, String>((ref, tripId) async {
  final rows = await ref.watch(supabaseProvider).from('trip_members').select(Member.columns).eq('trip_id', tripId).order('created_at');
  return rows.map(Member.fromJson).toList();
});

/// The signed-in user's id.
final meProvider = Provider<String?>((ref) => ref.watch(supabaseProvider).auth.currentUser?.id);

final expenseActionsProvider = Provider<ExpenseActions>((ref) => ExpenseActions(ref.watch(supabaseProvider), ref.watch(ratesProvider)));

/// What the expense form fills in.
class ExpenseInput {
  const ExpenseInput({
    required this.amount,
    required this.currency,
    required this.category,
    required this.paidBy,
    required this.spentOn,
    required this.isShared,
    this.description,
    this.itineraryItemId,
    this.placeId,
  });

  final double amount;
  final String currency;
  final ExpenseCategory category;
  final String paidBy;
  final DateTime spentOn;
  final bool isShared;
  final String? description;
  final String? itineraryItemId;
  final String? placeId;
}

class ExpenseException implements Exception {
  const ExpenseException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Writes to `expenses` with the user's own client, as the web app's expenses store does.
class ExpenseActions {
  const ExpenseActions(this._db, this._rates);

  final SupabaseClient _db;
  final Rates _rates;

  Future<double> _rate(ExpenseInput input, String home) async {
    final rate = await _rates.rateToHome(input.currency, home, input.spentOn);
    if (rate == null) throw const ExpenseException('אין שער המרה למטבע הזה. בדקו את החיבור ונסו שוב.');
    return rate;
  }

  Map<String, dynamic> _fields(ExpenseInput input, double rate) => {
    'amount': input.amount,
    'currency': input.currency,
    'rate_to_home': rate,
    'category': input.category.name,
    'description': (input.description?.trim().isEmpty ?? true) ? null : input.description!.trim(),
    'paid_by': input.paidBy,
    'spent_on': isoDay(input.spentOn),
    'is_shared': input.isShared,
    'itinerary_item_id': input.itineraryItemId,
    'place_id': input.placeId,
  };

  Future<void> add(String tripId, ExpenseInput input, {required String home}) async {
    final rate = await _rate(input, home);
    await _db.from('expenses').insert({'trip_id': tripId, ..._fields(input, rate)});
  }

  /// Keeps the stored rate unless the currency or the day changed.
  Future<void> update(Expense before, ExpenseInput input, {required String home}) async {
    final same = input.currency == before.currency && sameDay(input.spentOn, before.spentOn);
    final rate = same ? before.rateToHome : await _rate(input, home);
    await _db.from('expenses').update(_fields(input, rate)).eq('id', before.id);
  }

  Future<void> delete(Expense expense) => _db.from('expenses').delete().eq('id', expense.id);

  /// The name the summary shows for the user on this trip.
  Future<void> setMyName(String tripId, String userId, String name) {
    final display = name.trim();
    return _db
        .from('trip_members')
        .update({'display_name': display.isEmpty ? null : display.substring(0, display.length.clamp(0, 40))})
        .eq('trip_id', tripId)
        .eq('user_id', userId);
  }
}
