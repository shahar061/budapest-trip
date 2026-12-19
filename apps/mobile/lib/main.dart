import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/config.dart';
import 'src/data/live_sync.dart';
import 'src/router.dart';
import 'src/share/share_intake.dart';
import 'src/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Without settings the app still opens, on a sign-in screen that names what is missing.
  await Supabase.initialize(
    url: Config.supabaseUrl.isEmpty ? 'https://example.invalid' : Config.supabaseUrl,
    publishableKey: Config.supabaseAnonKey.isEmpty ? 'missing' : Config.supabaseAnonKey,
  );
  runApp(const ProviderScope(child: TripsApp()));
}

class TripsApp extends ConsumerStatefulWidget {
  const TripsApp({super.key});

  @override
  ConsumerState<TripsApp> createState() => _TripsAppState();
}

class _TripsAppState extends ConsumerState<TripsApp> {
  @override
  void initState() {
    super.initState();
    // Links shared from TikTok, Instagram or a browser through Android's share sheet.
    ShareIntake(ref.read(routerProvider)).start();
  }

  @override
  Widget build(BuildContext context) {
    // Saves expenses that were added without signal.
    ref.watch(outboxSyncProvider);
    return MaterialApp.router(
      title: 'הטיולים שלנו',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: ref.watch(routerProvider),
      locale: const Locale('he'),
      supportedLocales: const [Locale('he')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
