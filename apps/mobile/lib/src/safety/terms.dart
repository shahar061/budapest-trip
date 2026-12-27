import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/providers.dart';
import '../l10n.dart';
import '../notifications/countdown_service.dart' show prefsProvider;
import '../settings/settings_screen.dart' show openPrivacyPolicy, openTerms;
import '../theme.dart';
import 'sheet_parts.dart';

/// The terms people agree to now: TERMS_DATE in the web app's lib/legal.ts. Raise it with a change
/// that needs a new agreement, and everyone is asked again.
const termsVersion = '2026-12-27';

/// Where the signed-in user stands on the terms.
enum TermsState {
  /// Signed out, agreed, or not known because there is no connection.
  clear,
  checking,

  /// Hasn't agreed to [termsVersion].
  ask,
}

/// The agreement belongs to the account (user_settings); the phone remembers it so the app opens
/// without asking the database, also offline. When the account can't be read the app opens, and
/// asks the next time it can.
class TermsNotifier extends Notifier<TermsState> {
  static String _key(String user) => 'terms.$user';

  @override
  TermsState build() {
    final auth = ref.watch(supabaseProvider).auth;
    final sub = auth.onAuthStateChange.listen((s) {
      if (s.event == AuthChangeEvent.signedIn || s.event == AuthChangeEvent.signedOut) _check();
    });
    ref.onDispose(sub.cancel);
    final user = auth.currentUser?.id;
    if (user == null || _known(user)) return TermsState.clear;
    unawaited(Future.microtask(_check));
    return TermsState.checking;
  }

  bool _known(String user) => ref.read(prefsProvider).getString(_key(user)) == termsVersion;

  Future<void> _check() async {
    final db = ref.read(supabaseProvider);
    final user = db.auth.currentUser?.id;
    if (user == null || _known(user)) {
      state = TermsState.clear;
      return;
    }
    if (state != TermsState.ask) state = TermsState.checking;
    TermsState found;
    try {
      final row = await db.from('user_settings').select('terms_version').maybeSingle().timeout(const Duration(seconds: 6));
      found = row?['terms_version'] == termsVersion ? TermsState.clear : TermsState.ask;
      if (found == TermsState.clear) await ref.read(prefsProvider).setString(_key(user), termsVersion);
    } catch (_) {
      found = TermsState.clear;
    }
    // Someone else may have signed in meanwhile.
    if (ref.mounted && db.auth.currentUser?.id == user) state = found;
  }

  /// Saves the agreement. False when it couldn't be saved.
  Future<bool> agree() async {
    final db = ref.read(supabaseProvider);
    final user = db.auth.currentUser?.id;
    if (user == null) return false;
    final now = DateTime.now().toUtc().toIso8601String();
    try {
      await db.from('user_settings').upsert({'user_id': user, 'terms_version': termsVersion, 'terms_accepted_at': now, 'updated_at': now});
      await ref.read(prefsProvider).setString(_key(user), termsVersion);
    } catch (_) {
      return false;
    }
    state = TermsState.clear;
    return true;
  }
}

final termsProvider = NotifierProvider<TermsNotifier, TermsState>(TermsNotifier.new);

/// Covers the whole app, whatever screen it opened on, until the user agrees to the terms.
class TermsGate extends ConsumerWidget {
  const TermsGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final terms = ref.watch(termsProvider);
    if (terms == TermsState.clear) return child;
    return Stack(
      children: [
        // Kept underneath, so it is loaded and on its screen once they agree.
        ExcludeFocus(child: ExcludeSemantics(child: child)),
        Positioned.fill(
          child: terms == TermsState.checking
              ? const ColoredBox(color: Sunset.ground, child: Center(child: CircularProgressIndicator()))
              : const TermsScreen(),
        ),
      ],
    );
  }
}

class TermsScreen extends ConsumerStatefulWidget {
  const TermsScreen({super.key});

  @override
  ConsumerState<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends ConsumerState<TermsScreen> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _agree() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    final saved = await ref.read(termsProvider.notifier).agree();
    if (mounted) {
      setState(() {
        _busy = false;
        _failed = !saved;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget link(String label, VoidCallback onTap) => TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: Sunset.coralInk, minimumSize: const Size(48, 44)),
      child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, decoration: TextDecoration.underline)),
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
                children: [
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CircleAvatar(
                      radius: 32,
                      backgroundColor: Sunset.coralTint,
                      foregroundColor: Sunset.coralInk,
                      child: Icon(Icons.favorite_border_rounded, size: 32),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.termsTitle, style: Theme.of(context).textTheme.headlineLarge?.copyWith(height: 1.2)),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      children: [
                        SheetLine(Icons.people_outline_rounded, l10n.termsKnown),
                        SheetLine(Icons.block_rounded, l10n.termsRespect),
                        SheetLine(Icons.description_outlined, l10n.termsOwn),
                        SheetLine(Icons.flag_outlined, l10n.termsReport),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.termsAgreeNote(l10n.termsAgree), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, height: 1.5, color: Sunset.muted)),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [link(l10n.terms, () => openTerms(l10n)), link(l10n.privacyPolicy, () => openPrivacyPolicy(l10n))],
                  ),
                  const SizedBox(height: 6),
                  SheetError(_failed ? l10n.travelersFailed : null),
                  MainButton(label: l10n.termsAgree, busy: _busy, onTap: _agree),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
