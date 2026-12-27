import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/destinations.dart';
import '../data/invitations.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../safety/sheet_parts.dart';
import '../theme.dart';
import '../widgets/account_button.dart';
import '../widgets/async_view.dart';
import '../widgets/onward_chevron.dart';
import 'invitation_card.dart';
import 'trip_removal.dart';

/// Whether the app was just opened and hasn't settled on a screen yet.
class Launch {
  bool pending = true;
}

final launchProvider = Provider<Launch>((ref) => Launch());

/// The trip that is on today, if any.
Trip? tripOn(List<Trip> trips, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  return trips.where((t) => !today.isBefore(t.startDate) && !today.isAfter(t.endDate)).firstOrNull;
}

/// The first screen after sign-in: the user's trips, coming ones first, or a welcome with a
/// button to create the first one. Invitations wait on top until they are answered.
/// During a trip, opening the app goes straight to it.
class TripsScreen extends ConsumerStatefulWidget {
  const TripsScreen({super.key, this.now});

  /// Today, for tests.
  final DateTime? now;

  @override
  ConsumerState<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends ConsumerState<TripsScreen> {
  // An invitation sent meanwhile shows when the app comes back to the front.
  late final _lifecycle = AppLifecycleListener(onResume: () => ref.invalidate(invitationsProvider));

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now;
    final trips = ref.watch(tripsProvider);
    final invitations = ref.watch(invitationsProvider).value ?? const <Invitation>[];
    final launch = ref.read(launchProvider);
    if (launch.pending && trips.value != null) {
      launch.pending = false;
      if (tripOn(trips.value!, now ?? DateTime.now()) case final trip?) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) context.go('/t/${trip.id}');
        });
      }
    }
    final hasTrips = trips.value?.isNotEmpty ?? false;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  Expanded(child: Text(AppLocalizations.of(context).appName, style: Theme.of(context).textTheme.headlineLarge)),
                  if (hasTrips) ...[
                    RoundButton(
                      tooltip: AppLocalizations.of(context).newTrip,
                      color: Sunset.coral,
                      onPressed: () => openNewTrip(context),
                      child: const Icon(Icons.add_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const AccountButton(),
                ],
              ),
            ),
            Expanded(
              child: AsyncView(
                value: trips,
                onRetry: () => ref.invalidate(tripsProvider),
                builder: (list) => RefreshIndicator(
                  onRefresh: () {
                    ref.invalidate(invitationsProvider);
                    return ref.refresh(tripsProvider.future);
                  },
                  child: list.isEmpty
                      ? _NoTrips(invitations: invitations)
                      : _TripList(trips: list, invitations: invitations, now: now ?? DateTime.now()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the new-trip wizard over whatever is showing.
void openNewTrip(BuildContext context) {
  HapticFeedback.mediumImpact();
  context.push('/new');
}

/// Coming and current trips, soonest first, then past ones, newest first.
class _TripList extends StatelessWidget {
  const _TripList({required this.trips, required this.invitations, required this.now});

  final List<Trip> trips;
  final List<Invitation> invitations;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final today = DateTime(now.year, now.month, now.day);
    final coming = trips.where((t) => !t.endDate.isBefore(today)).toList()..sort((a, b) => a.startDate.compareTo(b.startDate));
    final past = trips.where((t) => t.endDate.isBefore(today)).toList()..sort((a, b) => b.startDate.compareTo(a.startDate));
    const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Sunset.muted);
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      children: [
        if (invitations.isNotEmpty) ...[
          Text(l10n.inviteHeading, style: label),
          const SizedBox(height: 10),
          _Invitations(invitations),
          const SizedBox(height: 4),
        ],
        if (coming.isNotEmpty) ...[
          Text(l10n.tripsComing, style: label),
          const SizedBox(height: 10),
          for (final (i, t) in coming.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: TripCard(trip: t, color: i.isEven ? Sunset.violet : Sunset.coral, today: today),
            ),
        ],
        if (past.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(l10n.tripsPast, style: label),
          const SizedBox(height: 10),
          for (final t in past)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: _PastTripRow(trip: t)),
        ],
        const SizedBox(height: 4),
        const NewTripTile(height: 96),
        const SizedBox(height: 8),
        const RecentlyDeletedLink(),
      ],
    );
  }
}

/// "12.3–19.3.27"
String tripDates(Trip t) => '${DateFormat('d.M').format(t.startDate)}–${DateFormat('d.M.yy').format(t.endDate)}';

/// The flags of the trip's countries, or '' for trips from before cities had countries.
String tripFlags(Trip t) => t.countryCodes.map(flagEmoji).join(' ');

/// "עוד 83 ימים", "מחר יוצאים", "עכשיו בטיול".
String countdown(AppLocalizations l10n, Trip t, DateTime today) {
  final days = DateTime.utc(t.startDate.year, t.startDate.month, t.startDate.day)
      .difference(DateTime.utc(today.year, today.month, today.day))
      .inDays;
  return days <= 0 ? l10n.countdownNow : l10n.countdownDays(days);
}

class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip, required this.color, required this.today});

  final Trip trip;
  final Color color;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final flags = tripFlags(trip);
    return Material(
      color: color,
      elevation: 8,
      shadowColor: color.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => context.go('/t/${trip.id}'),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _DatePill(text: tripDates(trip)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      countdown(AppLocalizations.of(context), trip, today),
                      textAlign: TextAlign.end,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(trip.name, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
              if (trip.destination != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    [if (flags.isNotEmpty) flags, trip.destination!].join('  '),
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.92), fontSize: 15),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(color: Sunset.sun, borderRadius: BorderRadius.circular(99)),
    child: Text(text, style: const TextStyle(color: Sunset.ink, fontWeight: FontWeight.w800, fontSize: 14)),
  );
}

class _PastTripRow extends StatelessWidget {
  const _PastTripRow({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) => Material(
    color: Sunset.ink,
    borderRadius: BorderRadius.circular(24),
    child: InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => context.go('/t/${trip.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(trip.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(tripDates(trip), style: const TextStyle(color: Color(0xFFD9D2E6), fontSize: 14)),
                ],
              ),
            ),
            const OnwardChevron(color: Colors.white),
          ],
        ),
      ),
    ),
  );
}

/// A dashed "טיול חדש" tile, at the end of the trips list and in the trip switcher.
class NewTripTile extends StatelessWidget {
  const NewTripTile({super.key, this.height = 58, this.onTap});

  final double height;

  /// Defaults to opening the wizard.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _DashedBorder(color: Sunset.coral, radius: 22),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap ?? () => openNewTrip(context),
        child: SizedBox(
          height: height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_rounded, color: Sunset.coralInk),
              const SizedBox(width: 8),
              Text(AppLocalizations.of(context).newTrip, style: const TextStyle(color: Sunset.coralInk, fontSize: 17, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(1.25));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 13) {
        canvas.drawPath(metric.extractPath(d, d + 7), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

class _Invitations extends StatelessWidget {
  const _Invitations(this.invitations);

  final List<Invitation> invitations;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final i in invitations)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: InvitationCard(key: ValueKey(i.tripId), invitation: i),
        ),
    ],
  );
}

/// No trips yet: a picture, one big button, and a word for people waiting for an invite. An
/// invitation that is already there comes first.
class _NoTrips extends StatelessWidget {
  const _NoTrips({required this.invitations});

  final List<Invitation> invitations;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: SizedBox(height: invitations.isEmpty ? 260 : 190, child: const CustomPaint(painter: _TravelPicture())),
      ),
      const SizedBox(height: 22),
      if (invitations.isNotEmpty) ...[
        Text(AppLocalizations.of(context).inviteWaitingTitle, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 14),
        _Invitations(invitations),
        const SizedBox(height: 2),
        PlainButton(label: AppLocalizations.of(context).inviteOwnTrip, onTap: () => openNewTrip(context)),
        const SizedBox(height: 8),
        const RecentlyDeletedLink(),
      ] else ...[
        Text(AppLocalizations.of(context).noTripsTitle, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context).noTripsBody,
          style: const TextStyle(fontSize: 16, height: 1.5, color: Sunset.muted),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 60,
          child: FilledButton.icon(
            onPressed: () => openNewTrip(context),
            style: FilledButton.styleFrom(
              shape: const StadiumBorder(),
              elevation: 6,
              shadowColor: Sunset.coral,
              textStyle: const TextStyle(fontFamily: 'Rubik', fontSize: 19, fontWeight: FontWeight.w700),
            ),
            icon: const Icon(Icons.add_rounded, size: 26),
            label: Text(AppLocalizations.of(context).newTrip),
          ),
        ),
        // With every trip deleted, restoring has to be reachable from here too.
        const SizedBox(height: 8),
        const RecentlyDeletedLink(),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Sunset.violetTint,
                foregroundColor: Sunset.violet,
                child: Icon(Icons.mail_outline_rounded, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppLocalizations.of(context).waitingInviteTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      AppLocalizations.of(context).waitingInviteBody,
                      style: const TextStyle(fontSize: 14, height: 1.45, color: Sunset.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

/// Sun, two hills, a dotted route and a map pin, in the app's colors.
class _TravelPicture extends CustomPainter {
  const _TravelPicture();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFFE3D8));
    canvas.drawCircle(Offset(w * 0.3, h * 0.33), h * 0.21, Paint()..color = Sunset.sun);
    canvas.drawOval(Rect.fromLTWH(w * 0.1, h * 0.66, w * 1.4, h * 0.9), Paint()..color = Sunset.violet);
    canvas.drawOval(Rect.fromLTWH(-w * 0.55, h * 0.76, w * 1.3, h * 0.85), Paint()..color = Sunset.coral);

    final route = Path()
      ..moveTo(w * 0.15, h * 0.86)
      ..cubicTo(w * 0.32, h * 0.7, w * 0.45, h * 0.8, w * 0.56, h * 0.58)
      ..cubicTo(w * 0.66, h * 0.4, w * 0.76, h * 0.42, w * 0.79, h * 0.3);
    final dots = Paint()..color = Sunset.ink;
    for (final metric in route.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 12) {
        canvas.drawCircle(metric.getTangentForOffset(d)!.position, 1.8, dots);
      }
    }
    canvas.drawCircle(Offset(w * 0.15, h * 0.86), 7, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(w * 0.15, h * 0.86), 7, Paint()
      ..color = Sunset.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3);

    // The pin: a teardrop pointing down at the route's end.
    final tip = Offset(w * 0.79, h * 0.27);
    const r = 24.0;
    final pin = Path()
      ..moveTo(tip.dx, tip.dy)
      ..quadraticBezierTo(tip.dx - r, tip.dy - r * 1.1, tip.dx - r, tip.dy - r * 1.9)
      ..arcToPoint(Offset(tip.dx + r, tip.dy - r * 1.9), radius: const Radius.circular(r))
      ..quadraticBezierTo(tip.dx + r, tip.dy - r * 1.1, tip.dx, tip.dy);
    canvas.drawPath(pin, Paint()..color = Sunset.ink);
    canvas.drawCircle(Offset(tip.dx, tip.dy - r * 1.9), 9, Paint()..color = Sunset.sun);
  }

  @override
  bool shouldRepaint(_TravelPicture old) => false;
}
