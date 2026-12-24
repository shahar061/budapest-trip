import 'package:material_ui/material_ui.dart';

/// Direction A, "Sunset Pop": warm, light and punchy.
abstract final class Sunset {
  static const coral = Color(0xFFFF4D6D);
  static const coralInk = Color(0xFFC2183E); // coral text on light tints (passes 4.5:1)
  static const coralTint = Color(0xFFFFE3E8);
  static const violet = Color(0xFF7B2FF7);
  static const violetTint = Color(0xFFEFE6FF);
  static const sun = Color(0xFFFFC233);
  static const sunTint = Color(0xFFFFF0C7);
  static const ink = Color(0xFF1B1036);
  static const muted = Color(0xFF6B6180);
  static const ground = Color(0xFFFFF6F1);
  static const surface = Colors.white;
  static const line = Color(0xFFF0C9BD);
  static const mint = Color(0xFF0E8A5F);
  static const mintInk = Color(0xFF0B7450); // mint text on its tint (passes 4.5:1)
  static const mintTint = Color(0xFFDFF7EC);

  // Weather: a pale sky with dark blue text on it.
  static const skyTint = Color(0xFFE2EFFD);
  static const skyInk = Color(0xFF1A5796);
  static const skyCloud = Color(0xFF7FA9D6);

  static const radius = 20.0;
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Rubik',
    colorScheme: ColorScheme.fromSeed(
      seedColor: Sunset.coral,
      primary: Sunset.coral,
      onPrimary: Colors.white,
      secondary: Sunset.violet,
      onSecondary: Colors.white,
      tertiary: Sunset.sun,
      surface: Sunset.ground,
      onSurface: Sunset.ink,
    ),
    scaffoldBackgroundColor: Sunset.ground,
  );
  final text = base.textTheme.apply(bodyColor: Sunset.ink, displayColor: Sunset.ink);
  return base.copyWith(
    textTheme: text.copyWith(
      headlineLarge: text.headlineLarge?.copyWith(fontWeight: FontWeight.w800, fontSize: 30),
      headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800, fontSize: 26),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(backgroundColor: Sunset.ground, foregroundColor: Sunset.ink, elevation: 0, scrolledUnderElevation: 0),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontFamily: 'Rubik', fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
