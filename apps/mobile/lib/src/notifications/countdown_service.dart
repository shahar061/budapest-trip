import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_localizations.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../data/weather.dart';
import '../settings/language.dart';
import '../theme.dart';
import 'countdown.dart';

/// The phone's saved choices: which of the four reminders are off, and which trips are muted.
final prefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('override in main'));

class CountdownSettings {
  const CountdownSettings({this.off = const {}, this.muted = const {}});

  final Set<Countdown> off;
  final Set<String> muted;
}

class CountdownSettingsNotifier extends Notifier<CountdownSettings> {
  static const _off = 'countdown.off';
  static const _muted = 'countdown.muted';

  SharedPreferences get _prefs => ref.read(prefsProvider);

  @override
  CountdownSettings build() {
    final prefs = ref.watch(prefsProvider);
    return CountdownSettings(
      off: {
        for (final name in prefs.getStringList(_off) ?? const <String>[])
          ?Countdown.values.asNameMap()[name],
      },
      muted: (prefs.getStringList(_muted) ?? const <String>[]).toSet(),
    );
  }

  void setKind(Countdown kind, bool on) {
    final off = {...state.off};
    on ? off.remove(kind) : off.add(kind);
    state = CountdownSettings(off: off, muted: state.muted);
    unawaited(_prefs.setStringList(_off, [for (final k in off) k.name]));
  }

  void setTrip(String tripId, bool on) {
    final muted = {...state.muted};
    on ? muted.remove(tripId) : muted.add(tripId);
    state = CountdownSettings(off: state.off, muted: muted);
    unawaited(_prefs.setStringList(_muted, muted.toList()));
  }
}

final countdownSettingsProvider = NotifierProvider<CountdownSettingsNotifier, CountdownSettings>(CountdownSettingsNotifier.new);

/// A tap on a reminder: the trip and where to go. `action` is "mute" for the Android button that
/// mutes the trip.
typedef CountdownTap = ({String tripId, CountdownTarget target, String? action});

CountdownTap? parseTap(String? payload, {String? action}) {
  final parts = payload?.split('|');
  if (parts == null || parts.length != 2 || parts[0].isEmpty) return null;
  final target = CountdownTarget.values.asNameMap()[parts[1]] ?? CountdownTarget.today;
  return (tripId: parts[0], target: target, action: action);
}

/// The phone's notification system. One per app.
class CountdownNotifications {
  CountdownNotifications([FlutterLocalNotificationsPlugin? plugin]) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  /// Taps that arrive while the app runs.
  final taps = StreamController<CountdownTap>.broadcast();

  static AndroidNotificationChannel _channel(AppLocalizations l10n) => AndroidNotificationChannel(
    'countdown',
    l10n.notifChannel,
    description: l10n.notifChannelHint,
    importance: Importance.high,
  );

  /// Creates the channel, or renames it in the phone's settings after a language change.
  Future<void> _saveChannel(AppLocalizations l10n) async => _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(_channel(l10n));

  /// Sets up the plugin and the phone's time zone. Returns the tap that opened the app, if any.
  Future<CountdownTap?> init() async {
    if (_ready || kIsWeb) return null;
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // An unknown zone name: times fall back to UTC, a few hours off at worst.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_trip'),
        // Permission is asked when there is a trip to remind about, not on first launch.
        iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
      ),
      onDidReceiveNotificationResponse: (r) {
        final tap = parseTap(r.payload, action: r.actionId);
        if (tap != null) taps.add(tap);
      },
    );
    _ready = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      final r = launch!.notificationResponse;
      return parseTap(r?.payload, action: r?.actionId);
    }
    return null;
  }

  /// Whether the phone lets the app show notifications.
  Future<bool> allowed() async {
    if (!_ready) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.areNotificationsEnabled() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) return (await ios.checkPermissions())?.isEnabled ?? false;
    return false;
  }

  /// Asks the phone for permission. Shows the system prompt only the first time.
  Future<bool> ask() async {
    if (!_ready) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) return await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    return false;
  }

  NotificationDetails _details(AppLocalizations l10n, Reminder r) => NotificationDetails(
    android: AndroidNotificationDetails(
      _channel(l10n).id,
      _channel(l10n).name,
      channelDescription: _channel(l10n).description,
      importance: Importance.high,
      priority: Priority.high,
      color: Sunset.coral,
      styleInformation: BigTextStyleInformation(r.body),
      subText: r.kind.label(l10n),
      actions: [
        AndroidNotificationAction('open', r.action(l10n), showsUserInterface: true),
        AndroidNotificationAction('mute', l10n.notifMute, showsUserInterface: true),
      ],
    ),
    iOS: DarwinNotificationDetails(threadIdentifier: 'trip-${r.tripId}', subtitle: r.kind.label(l10n)),
  );

  /// Replaces every scheduled reminder with [reminders].
  Future<void> replaceAll(AppLocalizations l10n, List<Reminder> reminders) async {
    if (!_ready) return;
    await _saveChannel(l10n);
    await _plugin.cancelAllPendingNotifications();
    for (final r in reminders) {
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: tz.TZDateTime(tz.local, r.at.year, r.at.month, r.at.day, r.at.hour),
        notificationDetails: _details(l10n, r),
        // A few minutes late is fine for a countdown, and needs no exact-alarm permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: r.title,
        body: r.body,
        payload: r.payload,
      );
    }
  }

  /// Shows [r] right away (the settings screen's test button).
  Future<void> showNow(AppLocalizations l10n, Reminder r) async {
    if (!_ready) return;
    await _saveChannel(l10n);
    await _plugin.show(id: 1, title: r.title, body: r.body, notificationDetails: _details(l10n, r), payload: r.payload);
  }

  Future<void> clear() async {
    if (_ready) await _plugin.cancelAllPendingNotifications();
  }
}

final countdownNotificationsProvider = Provider<CountdownNotifications>((ref) => CountdownNotifications());

/// Reads what the reminders talk about. Each fact is best-effort: a failure leaves it out.
class CountdownFactsReader {
  CountdownFactsReader(this._db, this._forecasts);

  final SupabaseClient _db;
  final Forecasts _forecasts;

  static const _wait = Duration(seconds: 8);

  Future<T?> _try<T>(Future<T> Function() read) async {
    try {
      return await read().timeout(_wait);
    } catch (_) {
      return null;
    }
  }

  Future<List<Trip>> upcomingTrips(DateTime today) async {
    final rows = await _db
        .from('trips')
        .select(Trip.columns)
        .gte('start_date', _day(today))
        .lte('start_date', _day(today.add(const Duration(days: 366))))
        .order('start_date')
        .timeout(_wait);
    return rows.map(Trip.fromJson).toList();
  }

  Future<CountdownFacts> read(Trip trip, DateTime today) async {
    final me = _db.auth.currentUser?.id;
    final (stays, documents, dayOne, checklist, weather) = await (
      _try(() async => (await _db.from('stays').select(Stay.columns).eq('trip_id', trip.id)).map(Stay.fromJson).toList()),
      _try(() async => (await _db.from('documents').select('id').eq('trip_id', trip.id)).length),
      _try(() => _dayOne(trip)),
      _try(() => _checklist(trip.id, me)),
      trip.startDate.difference(today).inDays <= 14 ? _try(() => _weather(trip)) : Future<Weather?>.value(),
    ).wait;
    return CountdownFacts(
      openTasks: checklist?.$1,
      packed: checklist?.$2,
      toPack: checklist?.$3,
      stays: stays ?? const [],
      documents: documents,
      dayOne: dayOne ?? const [],
      weather: weather,
    );
  }

  Future<List<(String, String)>> _dayOne(Trip trip) async {
    final (items, places) = await (
      _db.from('itinerary_items').select(ItineraryItem.columns).eq('trip_id', trip.id).eq('day', _day(trip.startDate)).order('start_time'),
      _db.from('places').select('id, name').eq('trip_id', trip.id),
    ).wait;
    final names = {for (final p in places) p['id'] as String: p['name'] as String};
    return [
      for (final i in items.map(ItineraryItem.fromJson))
        if (i.startTime != null && (i.title ?? names[i.placeId]) != null) (i.startTime!, (i.title ?? names[i.placeId])!),
    ];
  }

  /// (open tasks, my packed items, my items to pack). Null until the trip has a checklist.
  Future<(int, int?, int?)?> _checklist(String tripId, String? me) async {
    final (items, checks) = await (
      _db.from('checklist_items').select('id, kind, assignee, per_person').eq('trip_id', tripId),
      _db.from('checklist_checks').select('item_id, user_id').eq('trip_id', tripId),
    ).wait;
    if (items.isEmpty) return null;
    final ticked = <String, Set<String>>{};
    for (final c in checks) {
      ticked.putIfAbsent(c['item_id'] as String, () => {}).add(c['user_id'] as String);
    }
    bool done(Map<String, dynamic> i) {
      final by = ticked[i['id']] ?? const <String>{};
      return i['per_person'] == true ? by.contains(me) : by.isNotEmpty;
    }

    final tasks = items.where((i) => i['kind'] == 'task' && (i['assignee'] == null || i['assignee'] == me));
    final pack = items.where((i) => i['kind'] == 'pack' && (i['assignee'] == null || i['assignee'] == me)).toList();
    return (tasks.where((i) => !done(i)).length, pack.isEmpty ? null : pack.where(done).length, pack.isEmpty ? null : pack.length);
  }

  Future<Weather?> _weather(Trip trip) async {
    final city = trip.cities.firstOrNull;
    if (city == null) return null;
    final day = (await _forecasts.read(city.lat, city.lng, user: _db.auth.currentUser?.id))?.on(trip.startDate);
    return day == null ? null : Weather(maxC: day.max, minC: day.min, code: day.code);
  }

  static String _day(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

final countdownFactsProvider = Provider<CountdownFactsReader>((ref) => CountdownFactsReader(ref.watch(supabaseProvider), ref.watch(forecastsProvider)));

/// Keeps the phone's reminders in step with the trips: when the app starts, signs in, comes back
/// to the front and when a setting changes. Offline, the last schedule stays as it was.
final countdownSyncProvider = Provider<CountdownSync>((ref) {
  final sync = CountdownSync(ref);
  final auth = ref.watch(supabaseProvider).auth.onAuthStateChange.listen((s) {
    if (s.event == AuthChangeEvent.signedIn || s.event == AuthChangeEvent.signedOut || s.event == AuthChangeEvent.initialSession) {
      sync.soon();
    }
  });
  ref.listen(countdownSettingsProvider, (_, _) => sync.soon());
  // The scheduled ones were written in the old language.
  ref.listen(l10nProvider, (_, _) => sync.soon());
  final lifecycle = AppLifecycleListener(onResume: sync.soon);
  ref.onDispose(() {
    auth.cancel();
    lifecycle.dispose();
    sync.dispose();
  });
  return sync;
});

class CountdownSync {
  CountdownSync(this._ref);

  final Ref _ref;
  Timer? _timer;
  bool _running = false;
  bool _again = false;

  static const _asked = 'countdown.asked';

  void soon() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 2), run);
  }

  void dispose() => _timer?.cancel();

  Future<void> run() async {
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      await _run();
    } catch (_) {
      // No signal: keep what is scheduled.
    } finally {
      _running = false;
      if (_again) {
        _again = false;
        soon();
      }
    }
  }

  Future<void> _run() async {
    final notes = _ref.read(countdownNotificationsProvider);
    final db = _ref.read(supabaseProvider);
    if (db.auth.currentSession == null) {
      await notes.clear();
      return;
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final reader = _ref.read(countdownFactsProvider);
    final settings = _ref.read(countdownSettingsProvider);
    final l10n = _ref.read(l10nProvider);
    final trips = await reader.upcomingTrips(today);
    final reminders = <Reminder>[];
    for (final trip in trips.where((t) => !settings.muted.contains(t.id))) {
      if (plan(l10n, trip, const CountdownFacts(), now: now, off: settings.off).isEmpty) continue;
      reminders.addAll(plan(l10n, trip, await reader.read(trip, today), now: now, off: settings.off));
    }
    // iOS keeps at most 64 waiting notifications; the soonest matter most.
    reminders.sort((a, b) => a.at.compareTo(b.at));
    if (reminders.isNotEmpty) {
      final prefs = _ref.read(prefsProvider);
      if (prefs.getBool(_asked) != true) {
        await prefs.setBool(_asked, true);
        await notes.ask();
      }
    }
    await notes.replaceAll(l10n, reminders.take(60).toList());
  }
}
