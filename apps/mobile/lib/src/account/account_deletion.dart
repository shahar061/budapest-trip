import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/documents.dart';
import '../data/offline_cache.dart';
import '../data/outbox.dart';
import '../data/providers.dart';
import '../notifications/countdown_service.dart';

/// Someone who can take over a trip.
typedef Heir = ({String id, String name});

/// A trip the user organizes that others are on too.
class SharedTrip {
  const SharedTrip({required this.id, required this.name, required this.members});

  factory SharedTrip.fromJson(Map<String, dynamic> j) => SharedTrip(
    id: j['id'] as String,
    name: j['name'] as String,
    members: [
      for (final m in j['members'] as List) (id: (m as Map)['user_id'] as String, name: m['name'] as String? ?? '?'),
    ],
  );

  final String id;
  final String name;

  /// The others, in the order they joined. Never empty.
  final List<Heir> members;
}

/// What goes with the account (`account_deletion_preview`).
class DeletionPreview {
  const DeletionPreview({required this.shared, required this.ownTrips, required this.documents});

  factory DeletionPreview.fromJson(Map<String, dynamic> j) => DeletionPreview(
    shared: [for (final t in j['shared'] as List) SharedTrip.fromJson(Map<String, dynamic>.from(t as Map))],
    ownTrips: j['own_trips'] as int,
    documents: j['documents'] as int,
  );

  final List<SharedTrip> shared;

  /// Trips nobody else is on, and those in "Recently deleted".
  final int ownTrips;

  /// Documents the user uploaded, on any trip.
  final int documents;
}

/// Always read fresh: deleting needs a connection anyway.
final deletionPreviewProvider = FutureProvider.autoDispose<DeletionPreview>((ref) async {
  final json = await ref.watch(supabaseProvider).rpc<Map<String, dynamic>>('account_deletion_preview');
  return DeletionPreview.fromJson(json);
});

final accountDeletionProvider = Provider<AccountDeletion>(AccountDeletion.new);

class AccountDeletion {
  AccountDeletion(this._ref);

  final Ref _ref;

  /// Deletes the account for good, then everything of it on this phone, and signs out. [trips] maps
  /// each shared trip to its new organizer, or to null to delete it for everyone. Someone who signs
  /// in with Apple confirms with Apple first; closing that sheet throws `SignInCancelled` and
  /// nothing is deleted. False when they still have to remove the app from their Apple account.
  Future<bool> delete(Map<String, String?> trips) async {
    final auth = _ref.read(authServiceProvider);
    final user = userIdOf(_ref.read(supabaseProvider));
    final appleCode = await auth.appleCodeForDeletion();
    final appleRevoked = await _ref.read(webApiProvider).deleteAccount(trips, appleCode: appleCode);

    // The account is gone. Whatever fails from here on must not look like a failed deletion.
    Future<void> quietly(Future<void> Function() step) async {
      try {
        await step();
      } catch (_) {}
    }

    if (user != null) await _ref.read(offlineCacheProvider).clear(user);
    await quietly(_ref.read(outboxStoreProvider).clear);
    await quietly(_ref.read(docFilesProvider).clear);
    await quietly(_ref.read(countdownNotificationsProvider).clear);
    await quietly(() async {
      final prefs = _ref.read(prefsProvider);
      // The language stays: the sign-in screen that comes next is in it.
      for (final key in prefs.getKeys().where((k) => k != 'language')) {
        await prefs.remove(key);
      }
    });
    await quietly(auth.signOutHere);
    return appleRevoked;
  }
}
