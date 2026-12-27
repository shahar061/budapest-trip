import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../data/providers.dart';
import '../notifications/countdown_service.dart' show prefsProvider;

/// The app language the user picked, or [auto] to follow the phone. `pt` is Brazilian Portuguese.
enum LanguagePref {
  he,
  en,
  de,
  es,
  pt,
  it,
  auto;

  /// The locale MaterialApp is given; null lets the phone's own language decide.
  Locale? get locale => this == auto ? null : Locale(name);

  /// user_settings.locale: the language's code ('he', 'en'…), or null for "like my device".
  String? get column => this == auto ? null : name;

  static LanguagePref fromColumn(Object? value) => values.firstWhere((l) => l != auto && l.name == value, orElse: () => auto);
}

/// The first of the phone's languages that the app speaks, in the phone's order. Hebrew when there is none.
Locale resolveAppLocale(List<Locale>? phone) {
  for (final l in phone ?? const <Locale>[]) {
    // "iw" is the old code for Hebrew.
    final spoken = LanguagePref.fromColumn(l.languageCode == 'iw' ? 'he' : l.languageCode).locale;
    if (spoken != null) return spoken;
  }
  return const Locale('he');
}

/// The language setting. It belongs to the account (user_settings), so web and phone agree; the
/// phone keeps a copy so the app opens in the right language before signing in and offline.
/// A change made offline is remembered as unsent and pushed on the next sign-in or start.
class LanguageNotifier extends Notifier<LanguagePref> {
  static const _key = 'language';
  static const _unsent = 'language.unsent';

  @override
  LanguagePref build() {
    final auth = ref.watch(supabaseProvider).auth;
    final sub = auth.onAuthStateChange.listen((s) {
      if (s.event == AuthChangeEvent.signedIn || s.event == AuthChangeEvent.initialSession) unawaited(sync());
    });
    ref.onDispose(sub.cancel);
    return LanguagePref.values.asNameMap()[ref.read(prefsProvider).getString(_key)] ?? LanguagePref.auto;
  }

  /// Saves the choice on the phone at once, then to the account.
  Future<bool> set(LanguagePref value) async {
    state = value;
    final prefs = ref.read(prefsProvider);
    await prefs.setString(_key, value.name);
    await prefs.setBool(_unsent, true);
    return _push();
  }

  /// Sends an unsent choice, or else takes the account's (it may have changed on the web).
  Future<void> sync() async {
    if (ref.read(prefsProvider).getBool(_unsent) ?? false) {
      await _push();
      return;
    }
    final db = ref.read(supabaseProvider);
    if (db.auth.currentUser == null) return;
    try {
      final row = await db.from('user_settings').select('locale').maybeSingle();
      // No row: the user never chose, so the phone's own choice stays.
      if (row == null) return;
      final value = LanguagePref.fromColumn(row['locale']);
      if (value != state) {
        state = value;
        await ref.read(prefsProvider).setString(_key, value.name);
      }
    } catch (_) {
      // Offline: keep the phone's copy.
    }
  }

  Future<bool> _push() async {
    final db = ref.read(supabaseProvider);
    final user = db.auth.currentUser;
    if (user == null) return false;
    try {
      await db.from('user_settings').upsert({'user_id': user.id, 'locale': state.column, 'updated_at': DateTime.now().toUtc().toIso8601String()});
      await ref.read(prefsProvider).setBool(_unsent, false);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, LanguagePref>(LanguageNotifier.new);

/// The app's words outside the widget tree (reminders), in the language the app is showing.
final l10nProvider = Provider<AppLocalizations>((ref) {
  final chosen = ref.watch(languageProvider).locale;
  return lookupAppLocalizations(chosen ?? resolveAppLocale(PlatformDispatcher.instance.locales));
});
