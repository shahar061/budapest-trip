import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/config.dart';
import 'src/router.dart';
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

class TripsApp extends ConsumerWidget {
  const TripsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
