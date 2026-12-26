import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';
import 'providers.dart';
import 'rates.dart';

/// An expense added without signal, waiting on the phone to be saved.
class PendingExpense {
  const PendingExpense({
    required this.id,
    required this.tripId,
    required this.home,
    required this.fields,
    required this.createdAt,
    this.error,
  });

  factory PendingExpense.fromJson(Map<String, dynamic> j) => PendingExpense(
    id: j['id'] as String,
    tripId: j['trip_id'] as String,
    home: j['home'] as String,
    fields: Map<String, dynamic>.from(j['fields'] as Map),
    createdAt: DateTime.parse(j['created_at'] as String),
    error: j['error'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'trip_id': tripId,
    'home': home,
    'fields': fields,
    'created_at': createdAt.toIso8601String(),
    'error': error,
  };

  /// The row's id once saved, made on the phone so a retry can't save it twice.
  final String id;
  final String tripId;

  /// The trip's home currency, for the rate fetched when it is saved.
  final String home;

  /// The `expenses` columns, without `rate_to_home` (the rate of its day is fetched on saving).
  final Map<String, dynamic> fields;
  final DateTime createdAt;

  /// Set when the server refused the row: it stays on the phone until deleted.
  final String? error;

  PendingExpense withError(String? e) =>
      PendingExpense(id: id, tripId: tripId, home: home, fields: fields, createdAt: createdAt, error: e);

  String get currency => fields['currency'] as String;

  /// Shown in the ledger like a saved row. Its home amount uses the rate of the trip's latest
  /// expense in the same currency until the real rate is fetched.
  Expense toExpense(List<Expense> saved) {
    final known = saved.where((e) => e.currency == currency).toList()..sort((a, b) => b.spentOn.compareTo(a.spentOn));
    final rate = currency == home ? 1.0 : (known.firstOrNull?.rateToHome ?? 0);
    return Expense.fromJson({
      ...fields,
      'id': id,
      'rate_to_home': rate,
      'created_at': createdAt.toIso8601String(),
    }).asPending();
  }
}

extension on Expense {
  Expense asPending() => Expense(
    id: id,
    amount: amount,
    currency: currency,
    rateToHome: rateToHome,
    category: category,
    paidBy: paidBy,
    spentOn: spentOn,
    isShared: isShared,
    createdAt: createdAt,
    description: description,
    placeId: placeId,
    itineraryItemId: itineraryItemId,
    stayId: stayId,
    pending: true,
  );
}

/// The waiting expenses, in a file per signed-in user. Changes run one at a time.
class Outbox {
  Outbox({required this.user, Future<Directory> Function()? root, this.onChange}) : _root = root ?? _defaultRoot;

  final String? user;
  final Future<Directory> Function() _root;
  final void Function()? onChange;
  Future<void> _queue = Future.value();

  static Future<Directory> _defaultRoot() async => Directory('${(await getApplicationSupportDirectory()).path}/outbox');

  Future<File?> _file() async {
    if (user == null) return null;
    final dir = await _root();
    await dir.create(recursive: true);
    return File('${dir.path}/${user!.replaceAll(RegExp(r'[^A-Za-z0-9-]'), '_')}.json');
  }

  Future<List<PendingExpense>> all() async {
    final f = await _file();
    if (f == null || !await f.exists()) return [];
    try {
      final list = jsonDecode(await f.readAsString()) as List;
      return [for (final j in list) PendingExpense.fromJson(Map<String, dynamic>.from(j as Map))];
    } catch (_) {
      return [];
    }
  }

  Future<void> _write(List<PendingExpense> list) async {
    final f = await _file();
    if (f == null) return;
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(jsonEncode([for (final p in list) p.toJson()]), flush: true);
    await tmp.rename(f.path);
  }

  /// Runs [change] on the list after any earlier change finished, and saves the result.
  Future<void> _edit(List<PendingExpense> Function(List<PendingExpense>) change) {
    final next = _queue.then((_) async => _write(change(await all())));
    _queue = next.catchError((_) {});
    return next.then((_) => onChange?.call());
  }

  /// Drops everything that waits, with its file.
  Future<void> clear() async {
    await _queue;
    final f = await _file();
    if (f != null && await f.exists()) await f.delete();
  }

  Future<void> add(PendingExpense p) => _edit((l) => [...l, p]);
  Future<void> remove(String id) => _edit((l) => l.where((p) => p.id != id).toList());
  Future<void> replace(PendingExpense p) => _edit((l) => [for (final x in l) x.id == p.id ? p : x]);

  /// Saves what is waiting, oldest first. Stops at the first sign of no connection; a row the
  /// server refuses keeps its error and is skipped. Returns the trips that got new rows.
  Future<Set<String>> flush(SupabaseClient db, Rates rates) async {
    final saved = <String>{};
    for (final p in await all()) {
      if (p.error != null) continue;
      final rate = await rates.rateToHome(p.currency, p.home, DateTime.parse(p.fields['spent_on'] as String));
      if (rate == null) break;
      try {
        await db.from('expenses').insert({...p.fields, 'id': p.id, 'trip_id': p.tripId, 'rate_to_home': rate}).timeout(const Duration(seconds: 15));
      } on PostgrestException catch (e) {
        // 23505: saved already, by a try whose answer was lost.
        if (e.code != '23505') {
          await replace(p.withError(e.message));
          continue;
        }
      } catch (_) {
        break;
      }
      await remove(p.id);
      saved.add(p.tripId);
    }
    return saved;
  }
}

/// Bumped whenever the outbox changes, so the ledger re-reads it.
class OutboxVersion extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final outboxVersionProvider = NotifierProvider<OutboxVersion, int>(OutboxVersion.new);

final outboxStoreProvider = Provider<Outbox>((ref) {
  final version = ref.read(outboxVersionProvider.notifier);
  return Outbox(user: userIdOf(ref.watch(supabaseProvider)), onChange: version.bump);
});

/// The trip's expenses waiting to be saved.
final outboxProvider = FutureProvider.autoDispose.family<List<PendingExpense>, String>((ref, tripId) async {
  ref.watch(outboxVersionProvider);
  final all = await ref.watch(outboxStoreProvider).all();
  return all.where((p) => p.tripId == tripId).toList();
});

/// A row id made on the phone (UUID v4).
String newRowId() {
  final r = Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}
