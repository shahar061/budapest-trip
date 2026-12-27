import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import 'errors.dart';
import 'models.dart';
import 'money.dart';
import 'outbox.dart';
import 'offline_cache.dart';
import 'providers.dart';
import 'rates.dart';

final ratesProvider = Provider<Rates>((ref) => Rates());

/// The trip's expenses. RLS limits rows to the user's trips.
final expensesProvider = FutureProvider.autoDispose.family<List<Expense>, String>((ref, tripId) async {
  final db = ref.watch(supabaseProvider);
  final saved = await readThrough(
    ref,
    user: userIdOf(db),
    key: 'expenses-$tripId',
    fetch: () => db.from('expenses').select(Expense.columns).eq('trip_id', tripId).order('spent_on'),
    parse: (json) => rowsOf(json, Expense.fromJson),
  );
  // Expenses added without signal show up right away, marked as waiting.
  final waiting = await ref.watch(outboxProvider(tripId).future);
  return [...saved, ...waiting.map((p) => p.toExpense(saved))];
});

/// Everyone who is or was on the trip, in the order they joined (payers are colored by this order).
/// Former travelers have `active` false: list only active ones, but look names up in all.
final membersProvider = FutureProvider.autoDispose.family<List<Member>, String>((ref, tripId) {
  final db = ref.watch(supabaseProvider);
  return readThrough(
    ref,
    user: userIdOf(db),
    key: 'members-$tripId',
    fetch: () => db.rpc<List<dynamic>>('trip_travelers', params: {'p_trip': tripId}),
    parse: (json) => rowsOf(json, Member.fromJson),
  );
});

/// Emails invited to the trip that have not joined yet, oldest first.
final tripInvitesProvider = FutureProvider.autoDispose.family<List<TripInvite>, String>((ref, tripId) async {
  final rows = await ref.watch(supabaseProvider).from('trip_invites').select('email, declined_at').eq('trip_id', tripId).order('created_at');
  return rowsOf(rows, TripInvite.fromJson);
});

/// The signed-in user's id.
final meProvider = Provider<String?>((ref) => ref.watch(supabaseProvider).auth.currentUser?.id);

final expenseActionsProvider = Provider<ExpenseActions>(
  (ref) => ExpenseActions(ref.watch(supabaseProvider), ref.watch(ratesProvider), ref.watch(outboxStoreProvider)),
);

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

class ExpenseException extends AppException {
  const ExpenseException(this._text);
  final String Function(AppLocalizations l10n) _text;

  @override
  String text(AppLocalizations l10n) => _text(l10n);
}

/// Writes to `expenses` with the user's own client, as the web app's expenses store does.
class ExpenseActions {
  const ExpenseActions(this._db, this._rates, this._outbox);

  final SupabaseClient _db;
  final Rates _rates;
  final Outbox _outbox;

  Future<double> _rate(ExpenseInput input, String home) async {
    final rate = await _rates.rateToHome(input.currency, home, input.spentOn);
    if (rate == null) throw ExpenseException((l10n) => l10n.errRateRetry);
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

  /// Saves a new expense. Without signal it waits on the phone instead and is saved when the
  /// connection is back; returns false then.
  Future<bool> add(String tripId, ExpenseInput input, {required String home}) async {
    final id = newRowId();
    Future<bool> later() async {
      final fields = _fields(input, 0)..remove('rate_to_home');
      await _outbox.add(PendingExpense(id: id, tripId: tripId, home: home, fields: fields, createdAt: DateTime.now()));
      return false;
    }

    final rate = await _rates.rateToHome(input.currency, home, input.spentOn);
    if (rate == null) {
      // A currency the ECB knows with no rate means no connection; any other has no rate at all.
      if (rateCurrencies.contains(input.currency) && rateCurrencies.contains(home)) return later();
      throw ExpenseException((l10n) => l10n.errRate);
    }
    try {
      await _db.from('expenses').insert({'id': id, 'trip_id': tripId, ..._fields(input, rate)}).timeout(const Duration(seconds: 12));
      return true;
    } on PostgrestException {
      rethrow;
    } catch (_) {
      // The row carries its id, so if it did reach the server the later save is a no-op.
      return later();
    }
  }

  /// Keeps the stored rate unless the currency or the day changed.
  Future<void> update(Expense before, ExpenseInput input, {required String home}) async {
    if (before.pending) {
      // Still on the phone: change what will be saved.
      final waiting = (await _outbox.all()).where((p) => p.id == before.id).firstOrNull;
      if (waiting == null) return;
      final fields = _fields(input, 0)..remove('rate_to_home');
      await _outbox.replace(PendingExpense(id: waiting.id, tripId: waiting.tripId, home: home, fields: fields, createdAt: waiting.createdAt));
      return;
    }
    final same = input.currency == before.currency && sameDay(input.spentOn, before.spentOn);
    final rate = same ? before.rateToHome : await _rate(input, home);
    await _db.from('expenses').update(_fields(input, rate)).eq('id', before.id);
  }

  Future<void> delete(Expense expense) =>
      expense.pending ? _outbox.remove(expense.id) : _db.from('expenses').delete().eq('id', expense.id);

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
