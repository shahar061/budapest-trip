import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../theme.dart';
import '../widgets/async_view.dart';

class TripsScreen extends ConsumerWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trips = ref.watch(tripsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('הטיולים שלנו', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'התנתקות',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => ref.read(authServiceProvider).signOut(),
          ),
        ],
      ),
      body: AsyncView(
        value: trips,
        onRetry: () => ref.invalidate(tripsProvider),
        builder: (list) => list.isEmpty
            ? const _NoTrips()
            : RefreshIndicator(
                onRefresh: () => ref.refresh(tripsProvider.future),
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, i) => _TripCard(trip: list[i], color: _colors[i % _colors.length]),
                ),
              ),
      ),
    );
  }

  static const _colors = [Sunset.violet, Sunset.coral, Sunset.ink];
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip, required this.color});

  final Trip trip;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final dates = '${DateFormat('d.M').format(trip.startDate)}–${DateFormat('d.M.yy').format(trip.endDate)}';
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => context.go('/t/${trip.id}'),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(color: Sunset.sun, borderRadius: BorderRadius.circular(99)),
                child: Text(dates, style: const TextStyle(color: Sunset.ink, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 14),
              Text(trip.name, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
              if (trip.destination != null)
                Text(trip.destination!, style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 15)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoTrips extends StatelessWidget {
  const _NoTrips();

  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'עוד אין לך טיולים כאן. בקשו ממי שמתכנן את הטיול להזמין את כתובת המייל שלכם, או צרו טיול באתר.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, height: 1.5, color: Sunset.muted),
          ),
        ),
      );
}
