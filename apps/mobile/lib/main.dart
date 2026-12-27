import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'l10n/app_localizations.dart';
import 'src/config.dart';
import 'src/data/live_sync.dart';
import 'src/data/providers.dart';
import 'src/notifications/countdown_service.dart';
import 'src/router.dart';
import 'src/safety/terms.dart';
import 'src/settings/language.dart';
import 'src/share/share_intake.dart';
import 'src/theme.dart';
import 'src/usage/crash_reports.dart';
import 'src/usage/share_usage.dart';
import 'src/usage/usage_counter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // First, so it also sees what goes wrong while the app starts.
  if (sharesUsage(prefs)) await startCrashReports();
  // Without settings the app still opens, on a sign-in screen that names what is missing.
  await Supabase.initialize(
    url: Config.supabaseUrl.isEmpty ? 'https://example.invalid' : Config.supabaseUrl,
    publishableKey: Config.supabaseAnonKey.isEmpty ? 'missing' : Config.supabaseAnonKey,
  );
  final notifications = CountdownNotifications();
  // A reminder tapped while the app was closed opens it on that reminder's screen.
  CountdownTap? launchTap;
  try {
    launchTap = await notifications.init();
  } catch (_) {
    // The app works without reminders.
  }
  runApp(
    ProviderScope(
      observers: const [ProviderErrors()],
      overrides: [prefsProvider.overrideWithValue(prefs), countdownNotificationsProvider.overrideWithValue(notifications)],
      child: TripsApp(launchTap: launchTap),
    ),
  );
}

class TripsApp extends ConsumerStatefulWidget {
  const TripsApp({super.key, this.launchTap});

  final CountdownTap? launchTap;

  @override
  ConsumerState<TripsApp> createState() => _TripsAppState();
}

class _TripsAppState extends ConsumerState<TripsApp> {
  UsageCounter? _usage;

  @override
  void initState() {
    super.initState();
    // Links shared from TikTok, Instagram or a browser through Android's share sheet.
    ShareIntake(ref.read(routerProvider)).start();
    final router = ref.read(routerProvider);
    final settings = ref.read(countdownSettingsProvider.notifier);
    void open(CountdownTap tap) {
      // "השתק את הטיול" on Android: mute it, then show the trip's reminder settings.
      if (tap.action == 'mute') settings.setTrip(tap.tripId, false);
      openCountdownTap(router, tap);
    }

    ref.read(countdownNotificationsProvider).taps.stream.listen(open);
    unawaited(_countUsage(router));
    if (widget.launchTap case final tap?) WidgetsBinding.instance.addPostFrameCallback((_) => open(tap));
  }

  Future<void> _countUsage(GoRouter router) async {
    final version = (await PackageInfo.fromPlatform()).version;
    if (!mounted) return;
    final db = ref.read(supabaseProvider);
    _usage = UsageCounter(
      router: router,
      enabled: () => db.auth.currentUser != null && ref.read(shareUsageProvider),
      send: (screens) => db.rpc<void>(
        'record_usage',
        params: {'p_platform': Platform.isIOS ? 'ios' : 'android', 'p_version': version, 'p_screens': screens},
      ),
    )..start();
  }

  @override
  void dispose() {
    _usage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Saves expenses that were added without signal.
    ref.watch(outboxSyncProvider);
    // Keeps the trip countdown reminders in step with the trips.
    ref.watch(countdownSyncProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => TermsGate(child: child!),
      // The user's setting (user_settings), or the phone's language when it is "like my device".
      locale: ref.watch(languageProvider).locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: (phone, _) => resolveAppLocale(phone),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}
