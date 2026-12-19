import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../data/destinations.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../shell/more_screen.dart';
import '../theme.dart';
import '../widgets/async_view.dart';

/// The first screen after sign-in: the user's trips, coming ones first, or a welcome with a
/// button to create the first one. Only members see a trip, so someone waiting for an invite
/// sees the welcome until it arrives.
class TripsScreen extends ConsumerWidget {
  const TripsScreen({super.key, this.now});

  /// Today, for tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trips = ref.watch(tripsProvider);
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
                  Expanded(child: Text('הטיולים שלנו', style: Theme.of(context).textTheme.headlineLarge)),
                  if (hasTrips) ...[
                    _RoundButton(
                      tooltip: 'טיול חדש',
                      color: Sunset.coral,
                      onPressed: () => openNewTrip(context),
                      child: const Icon(Icons.add_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const _AccountButton(),
                ],
              ),
            ),
            Expanded(
              child: AsyncView(
                value: trips,
                onRetry: () => ref.invalidate(tripsProvider),
                builder: (list) => RefreshIndicator(
                  onRefresh: () => ref.refresh(tripsProvider.future),
                  child: list.isEmpty ? const _NoTrips() : _TripList(trips: list, now: now ?? DateTime.now()),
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
  const _TripList({required this.trips, required this.now});

  final List<Trip> trips;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final today = DateTime(now.year, now.month, now.day);
    final coming = trips.where((t) => !t.endDate.isBefore(today)).toList()..sort((a, b) => a.startDate.compareTo(b.startDate));
    final past = trips.where((t) => t.endDate.isBefore(today)).toList()..sort((a, b) => b.startDate.compareTo(a.startDate));
    const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Sunset.muted);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      children: [
        if (coming.isNotEmpty) ...[
          const Text('קרוב', style: label),
          const SizedBox(height: 10),
          for (final (i, t) in coming.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: TripCard(trip: t, color: i.isEven ? Sunset.violet : Sunset.coral, today: today),
            ),
        ],
        if (past.isNotEmpty) ...[
          const SizedBox(height: 4),
          const Text('היו', style: label),
          const SizedBox(height: 10),
          for (final t in past)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: _PastTripRow(trip: t)),
        ],
        const SizedBox(height: 4),
        const NewTripTile(height: 96),
      ],
    );
  }
}

/// "12.3–19.3.27"
String tripDates(Trip t) => '${DateFormat('d.M').format(t.startDate)}–${DateFormat('d.M.yy').format(t.endDate)}';

/// The flags of the trip's countries, or '' for trips from before cities had countries.
String tripFlags(Trip t) => t.countryCodes.map(flagEmoji).join(' ');

/// "עוד 83 ימים", "מחר יוצאים", "עכשיו בטיול".
String countdown(Trip t, DateTime today) {
  final days = DateTime.utc(t.startDate.year, t.startDate.month, t.startDate.day)
      .difference(DateTime.utc(today.year, today.month, today.day))
      .inDays;
  if (days <= 0) return 'עכשיו בטיול';
  if (days == 1) return 'מחר יוצאים';
  return 'עוד $days ימים';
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
                  const Spacer(),
                  Text(countdown(trip, today), style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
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
            const Icon(Icons.chevron_left_rounded, color: Colors.white),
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
    painter: _DashedBorder(color: Sunset.coral, radius: 22),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap ?? () => openNewTrip(context),
        child: SizedBox(
          height: height,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, color: Sunset.coralInk),
              SizedBox(width: 8),
              Text('טיול חדש', style: TextStyle(color: Sunset.coralInk, fontSize: 17, fontWeight: FontWeight.w700)),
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

/// No trips yet: a picture, one big button, and a word for people waiting for an invite.
class _NoTrips extends StatelessWidget {
  const _NoTrips();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: const SizedBox(height: 260, child: CustomPaint(painter: _TravelPicture())),
      ),
      const SizedBox(height: 22),
      Text('עוד אין כאן טיולים', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      const Text(
        'מתכננים לצאת? צרו טיול חדש והזמינו את מי שמצטרף. הכול נשמר אצל כולם בזמן אמת.',
        style: TextStyle(fontSize: 16, height: 1.5, color: Sunset.muted),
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
          label: const Text('טיול חדש'),
        ),
      ),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Sunset.violetTint,
              foregroundColor: Sunset.violet,
              child: Icon(Icons.mail_outline_rounded, size: 22),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('מחכים להזמנה?', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  SizedBox(height: 4),
                  Text(
                    'כשמישהו יזמין את המייל שאיתו נכנסתם, הטיול יופיע כאן. משכו למטה כדי לרענן.',
                    style: TextStyle(fontSize: 14, height: 1.45, color: Sunset.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.tooltip, required this.color, required this.onPressed, required this.child});

  final String tooltip;
  final Color color;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(customBorder: const CircleBorder(), onTap: onPressed, child: SizedBox.square(dimension: 44, child: Center(child: child))),
    ),
  );
}

/// The user's initial; opens a sheet with their email and sign-out.
class _AccountButton extends ConsumerWidget {
  const _AccountButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(supabaseProvider).auth.currentUser;
    final name = (user?.userMetadata?['full_name'] as String?) ?? user?.email ?? '';
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return _RoundButton(
      tooltip: 'החשבון שלי',
      color: Sunset.violet,
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        backgroundColor: Sunset.ground,
        builder: (sheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (name.isNotEmpty) Text(name, style: Theme.of(sheet).textTheme.titleMedium),
                if (user?.email != null && user!.email != name)
                  Text(user.email!, textDirection: TextDirection.ltr, textAlign: TextAlign.right, style: const TextStyle(color: Sunset.muted)),
                const SizedBox(height: 16),
                ListTile(
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  leading: const Icon(Icons.logout_rounded, color: Sunset.violet),
                  title: const Text('התנתקות', style: TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(sheet);
                    signOut(ref);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      child: Text(initial, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
    );
  }
}
