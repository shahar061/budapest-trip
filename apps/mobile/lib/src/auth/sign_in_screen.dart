import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../config.dart';
import '../data/providers.dart';
import '../settings/settings_screen.dart' show openPrivacyPolicy;
import '../theme.dart';
import 'auth_service.dart';
import 'reviewer_sign_in.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.missingConfig});

  /// Build settings that weren't passed. Defaults to [Config.missing]; tests set it.
  final List<String>? missingConfig;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  String? _busy; // 'google' or 'apple' while that sheet is open

  Future<void> _run(String which, Future<void> Function() signIn) async {
    setState(() => _busy = which);
    try {
      await signIn();
    } on SignInCancelled {
      // The user closed the sheet.
    } catch (e) {
      if (!mounted) return;
      final message = e is AuthException ? e.message : '$e';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).signInFailed(message))));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authServiceProvider);
    final text = Theme.of(context).textTheme;
    final missing = widget.missingConfig ?? Config.missing;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Sunset.coral,
      body: Column(
        children: [
          const Expanded(child: _Skyline()),
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Sunset.ground,
              borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
            ),
            padding: EdgeInsets.fromLTRB(28, 36, 28, 24 + MediaQuery.paddingOf(context).bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.appName, style: text.headlineLarge?.copyWith(fontSize: 36)),
                const SizedBox(height: 10),
                Text(
                  l10n.signInPitch,
                  style: text.bodyLarge?.copyWith(color: Sunset.muted, height: 1.5),
                ),
                const SizedBox(height: 28),
                if (missing.isNotEmpty)
                  Text(l10n.signInMissingConfig(missing.join(', ')), style: text.bodyMedium?.copyWith(color: Sunset.coralInk))
                else ...[
                  if (AuthService.offersApple) ...[
                    _ProviderButton(
                      label: l10n.signInApple,
                      icon: const Icon(Icons.apple, color: Colors.white),
                      background: Colors.black,
                      foreground: Colors.white,
                      busy: _busy == 'apple',
                      onPressed: _busy == null ? () => _run('apple', auth.signInWithApple) : null,
                    ),
                    const SizedBox(height: 12),
                  ],
                  _ProviderButton(
                    label: l10n.signInGoogle,
                    icon: const _GoogleG(),
                    background: Colors.white,
                    foreground: Sunset.ink,
                    border: Sunset.ink,
                    busy: _busy == 'google',
                    onPressed: _busy == null ? () => _run('google', auth.signInWithGoogle) : null,
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: TextButton(
                      onPressed: _busy == null ? () => showReviewerSignIn(context) : null,
                      style: TextButton.styleFrom(foregroundColor: Sunset.muted, minimumSize: const Size(48, 44)),
                      child: Text(l10n.signInReviewer, style: const TextStyle(fontSize: 13)),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text(l10n.signInInvitedOnly, textAlign: TextAlign.center, style: text.bodySmall?.copyWith(color: Sunset.muted)),
                Center(
                  child: TextButton(
                    onPressed: () => openPrivacyPolicy(l10n),
                    style: TextButton.styleFrom(foregroundColor: Sunset.muted, minimumSize: const Size(48, 44)),
                    child: Text(l10n.privacyPolicy, style: const TextStyle(fontSize: 13, decoration: TextDecoration.underline)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.busy,
    required this.onPressed,
    this.border,
  });

  final String label;
  final Widget icon;
  final Color background;
  final Color foreground;
  final Color? border;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background,
          disabledForegroundColor: foreground.withValues(alpha: 0.6),
          side: border == null ? null : BorderSide(color: border!, width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: busy
            ? SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: foreground))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [icon, const SizedBox(width: 10), Text(label)],
              ),
      ),
    );
  }
}

/// Google's "G", drawn so the app needs no image asset for it.
class _GoogleG extends StatelessWidget {
  const _GoogleG();

  @override
  Widget build(BuildContext context) => const Text(
        'G',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF4285F4)),
      );
}

/// Sun over the river and the Chain Bridge, in the Sunset palette.
class _Skyline extends StatelessWidget {
  const _Skyline();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: CustomPaint(painter: _SkylinePainter(), size: Size.infinite));
}

class _SkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawCircle(Offset(w * 0.3, h * 0.42), w * 0.24, Paint()..color = Sunset.sun);

    Path hill(double y, double dip) => Path()
      ..moveTo(0, h * y)
      ..quadraticBezierTo(w * 0.26, h * (y - dip), w * 0.52, h * (y - dip / 3))
      ..quadraticBezierTo(w * 0.78, h * (y + dip / 3), w, h * (y - dip / 2))
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill(0.74, 0.16), Paint()..color = Sunset.violet);
    canvas.drawPath(hill(0.86, 0.1), Paint()..color = const Color(0xFF5A1BC4));

    final bridge = Paint()..color = Sunset.ground;
    final deck = h * 0.7;
    final towerTop = h * 0.5;
    for (final x in [w * 0.2, w * 0.76]) {
      canvas.drawRRect(RRect.fromLTRBR(x, towerTop, x + 18, deck + 30, const Radius.circular(4)), bridge);
    }
    canvas.drawRRect(RRect.fromLTRBR(w * 0.03, deck, w * 0.97, deck + 10, const Radius.circular(5)), bridge);
    final cable = Path()
      ..moveTo(w * 0.05, deck - 6)
      ..quadraticBezierTo(w * 0.2 + 9, deck, w * 0.2 + 9, towerTop + 6)
      ..quadraticBezierTo(w * 0.48, deck + 10, w * 0.76 + 9, towerTop + 6)
      ..quadraticBezierTo(w * 0.76 + 9, deck, w * 0.95, deck - 6);
    canvas.drawPath(
      cable,
      Paint()
        ..color = Sunset.ground
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
