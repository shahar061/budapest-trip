import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// A trip the user was invited to and hasn't answered yet (`my_invites`). Until they join, this is
/// all they see of it.
class Invitation {
  const Invitation({
    required this.tripId,
    required this.tripName,
    required this.startDate,
    required this.endDate,
    required this.travelers,
    this.inviterId,
    this.inviterName,
    this.inviterEmail,
    this.blockedOnTrip = false,
  });

  factory Invitation.fromJson(Map<String, dynamic> j) => Invitation(
    tripId: j['trip_id'] as String,
    tripName: j['trip_name'] as String,
    startDate: DateTime.parse(j['start_date'] as String),
    endDate: DateTime.parse(j['end_date'] as String),
    travelers: j['travelers'] as int,
    inviterId: j['inviter_id'] as String?,
    inviterName: j['inviter_name'] as String?,
    inviterEmail: j['inviter_email'] as String?,
    blockedOnTrip: j['blocked_on_trip'] as bool? ?? false,
  );

  final String tripId;
  final String tripName;
  final DateTime startDate;
  final DateTime endDate;

  /// How many people are on the trip now.
  final int travelers;

  /// Null when whoever invited them deleted their account.
  final String? inviterId;
  final String? inviterName;
  final String? inviterEmail;

  /// Someone the user blocked is on the trip.
  final bool blockedOnTrip;
}

/// The invitations waiting for an answer, latest first. Not kept for offline: answering needs a
/// connection. Screens show nothing while it loads or when it fails.
final invitationsProvider = FutureProvider.autoDispose<List<Invitation>>((ref) async {
  final rows = await ref.watch(supabaseProvider).rpc<List<dynamic>>('my_invites');
  return rowsOf(rows, Invitation.fromJson);
});
