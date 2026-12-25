import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/providers.dart';
import '../l10n.dart';
import '../settings/language.dart';
import '../theme.dart';
import 'countdown.dart';
import 'countdown_service.dart';

/// עוד › התראות: the trip's countdown reminders, on or off, with when each one comes.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key, required this.tripId, this.now});

  final String tripId;

  /// For tests; defaults to the device clock.
  final DateTime? now;

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> with WidgetsBindingObserver {
  bool? _allowed;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Back from the phone's settings: the permission may have changed.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final allowed = await ref.read(countdownNotificationsProvider).allowed();
    if (mounted) setState(() => _allowed = allowed);
  }

  Future<void> _ask() async {
    final allowed = await ref.read(countdownNotificationsProvider).ask();
    if (mounted) setState(() => _allowed = allowed);
    if (allowed) ref.read(countdownSyncProvider).soon();
  }

  Future<void> _test(Trip trip) async {
    setState(() => _sending = true);
    final notes = ref.read(countdownNotificationsProvider);
    if (!await notes.allowed() && !await notes.ask()) {
      if (mounted) setState(() => _sending = false);
      await _check();
      return;
    }
    final now = DateTime.now();
    final facts = await ref.read(countdownFactsProvider).read(trip, DateTime(now.year, now.month, now.day));
    final l10n = ref.read(l10nProvider);
    final next = plan(l10n, trip, facts, now: now).firstOrNull ?? write(l10n, trip, Countdown.week, facts);
    await notes.showNow(l10n, next);
    if (mounted) {
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.notifTestSent)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(tripDataProvider(widget.tripId));
    final settings = ref.watch(countdownSettingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.notifTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: switch (data) {
        AsyncData(value: final d) => _body(d.trip, settings),
        AsyncError() => Center(
          child: Text(context.l10n.notifTripFailed, style: const TextStyle(color: Sunset.muted)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _body(Trip trip, CountdownSettings settings) {
    final now = widget.now ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysLeft = trip.startDate.difference(today).inDays;
    final tripOn = !settings.muted.contains(trip.id);
    final notifier = ref.read(countdownSettingsProvider.notifier);
    final dayFmt = DateFormat('EEEE d.M', context.l10n.localeName);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: [
        _TripCard(trip: trip, daysLeft: daysLeft),
        const SizedBox(height: 14),
        if (_allowed == false) ...[_Blocked(onAsk: _ask), const SizedBox(height: 14)],
        _Box(
          child: SwitchListTile(
            value: tripOn,
            onChanged: (on) => notifier.setTrip(trip.id, on),
            title: Text(context.l10n.notifThisTrip, style: const TextStyle(fontWeight: FontWeight.w600)),
            activeThumbColor: Colors.white,
            activeTrackColor: Sunset.coral,
          ),
        ),
        const SizedBox(height: 14),
        _Box(
          child: Column(
            children: [
              for (final (i, kind) in Countdown.values.indexed) ...[
                if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF1E8EE)),
                SwitchListTile(
                  value: tripOn && !settings.off.contains(kind),
                  onChanged: tripOn ? (on) => notifier.setKind(kind, on) : null,
                  title: Text(kind.label(context.l10n), style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    [
                      if (kind.at(trip.startDate).isAfter(now)) dayFmt.format(kind.at(trip.startDate)) else context.l10n.notifPast,
                      '${kind.hour.toString().padLeft(2, '0')}:00',
                      kind.what(context.l10n),
                    ].join(' · '),
                    style: const TextStyle(color: Sunset.muted, fontSize: 13),
                  ),
                  activeThumbColor: Colors.white,
                  activeTrackColor: Sunset.coral,
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 24),
          child: Text(
            context.l10n.notifHint,
            style: const TextStyle(color: Sunset.muted, fontSize: 13, height: 1.45),
          ),
        ),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _sending ? null : () => _test(trip),
            style: FilledButton.styleFrom(backgroundColor: Sunset.coral, shape: const StadiumBorder()),
            child: Text(_sending ? context.l10n.sending : context.l10n.notifTest, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip, required this.daysLeft});

  final Trip trip;
  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final range = context.l10n.dateRange(DateFormat('d.M').format(trip.startDate), DateFormat('d.M').format(trip.endDate));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(color: Sunset.violet, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(daysLeft >= 0 ? context.l10n.notifNextTrip : context.l10n.notifTrip, style: const TextStyle(color: Colors.white, fontSize: 14)),
                Text(
                  trip.stops.isNotEmpty ? trip.stops.first : trip.destination ?? trip.name,
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
                ),
                Text(range, style: const TextStyle(color: Colors.white, fontSize: 14)),
              ],
            ),
          ),
          if (daysLeft > 0)
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(color: Sunset.sun, shape: BoxShape.circle),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$daysLeft',
                    style: const TextStyle(color: Sunset.ink, fontSize: 26, fontWeight: FontWeight.w800, height: 1),
                  ),
                  Text(
                    context.l10n.notifDays(daysLeft),
                    style: const TextStyle(color: Sunset.ink, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Blocked extends StatelessWidget {
  const _Blocked({required this.onAsk});

  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Sunset.coralTint, borderRadius: BorderRadius.circular(Sunset.radius)),
    child: Row(
      children: [
        const Icon(Icons.notifications_off_rounded, color: Sunset.coralInk),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            context.l10n.notifBlocked,
            style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600),
          ),
        ),
        TextButton(onPressed: onAsk, child: Text(context.l10n.notifTurnOn)),
      ],
    ),
  );
}

class _Box extends StatelessWidget {
  const _Box({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Sunset.surface,
    clipBehavior: Clip.antiAlias,
    borderRadius: BorderRadius.circular(Sunset.radius),
    child: child,
  );
}
