import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers.dart';

/// What a report is about, as `content_reports.kind` names it.
enum ReportKind { person, invite, place, plan, document, stay, expense, checklist }

/// Why, as `content_reports.reason` names it.
enum ReportReason { spam, harassment, offensive, impersonation, other }

/// A trip the user and someone they are about to block are both on.
class TripInCommon {
  const TripInCommon({required this.id, required this.name, required this.organizerId, required this.organizerName});

  factory TripInCommon.fromJson(Map<String, dynamic> j) => TripInCommon(
    id: j['trip_id'] as String,
    name: j['name'] as String,
    organizerId: j['organizer_id'] as String,
    organizerName: j['organizer_name'] as String?,
  );

  final String id;
  final String name;
  final String organizerId;
  final String? organizerName;
}

class BlockedPerson {
  const BlockedPerson({required this.userId, required this.name, required this.since});

  factory BlockedPerson.fromJson(Map<String, dynamic> j) => BlockedPerson(
    userId: j['user_id'] as String,
    name: j['name'] as String?,
    since: DateTime.parse(j['created_at'] as String),
  );

  final String userId;
  final String? name;
  final DateTime since;
}

final blockedPeopleProvider = FutureProvider.autoDispose<List<BlockedPerson>>((ref) async {
  final rows = await ref.watch(supabaseProvider).rpc<List<dynamic>>('blocked_people');
  return rowsOf(rows, BlockedPerson.fromJson);
});

final tripsInCommonProvider = FutureProvider.autoDispose.family<List<TripInCommon>, String>((ref, userId) async {
  final rows = await ref.watch(supabaseProvider).rpc<List<dynamic>>('shared_trips', params: {'p_user': userId});
  return rowsOf(rows, TripInCommon.fromJson);
});

final safetyActionsProvider = Provider<SafetyActions>((ref) => SafetyActions(ref.watch(supabaseProvider)));

/// Whether the database refused a trip's or a traveler's name for an offensive word in it.
bool isNameRefused(Object error) => error is PostgrestException && error.message.contains('name not allowed');

/// Answering invitations, reporting and blocking. The database checks each one.
class SafetyActions {
  const SafetyActions(this._db);

  final SupabaseClient _db;

  Future<void> accept(String tripId) => _db.rpc<void>('accept_invite', params: {'p_trip': tripId});

  Future<void> decline(String tripId, {bool undo = false}) =>
      _db.rpc<void>('decline_invite', params: {'p_trip': tripId, 'p_undo': undo});

  /// [itemId] is the reported row; for a person, their user id; for an invitation, null.
  Future<void> report({
    required String tripId,
    required ReportKind kind,
    String? itemId,
    required ReportReason reason,
    String details = '',
  }) => _db.rpc<void>(
    'report_content',
    params: {'p_trip': tripId, 'p_kind': kind.name, 'p_item': itemId, 'p_reason': reason.name, 'p_details': details},
  );

  /// Blocks someone, and in the same step takes them off the trips in [remove] (ones the user
  /// organizes) and the user off the trips in [leave].
  Future<void> block(String userId, {List<String> remove = const [], List<String> leave = const []}) =>
      _db.rpc<void>('block_user', params: {'p_user': userId, 'p_remove': remove, 'p_leave': leave});

  Future<void> unblock(String userId) => _db.from('user_blocks').delete().eq('blocked', userId);
}
