import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../config.dart';
import '../imports/ai_permission.dart';
import '../theme.dart';
import '../usage/share_usage.dart';
import '../widgets/onward_chevron.dart';
import 'language.dart';

/// Opens the privacy policy on the website, in the language the app is showing.
Future<void> openPrivacyPolicy(AppLocalizations l10n) => _openPage('/privacy', l10n);

/// The same for the terms of use.
Future<void> openTerms(AppLocalizations l10n) => _openPage('/terms', l10n);

Future<void> _openPage(String path, AppLocalizations l10n) => launchUrl(
  Uri.parse(Config.webAppUrl).replace(path: path, queryParameters: {'lang': l10n.localeName}),
  mode: LaunchMode.inAppBrowserView,
);

/// The user's own settings, the same on every trip. Opened from עוד and from the account sheet.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(languageProvider);

    Future<void> choose(LanguagePref value) async {
      if (value == current) return;
      HapticFeedback.selectionClick();
      final messenger = ScaffoldMessenger.of(context);
      final saved = await ref.read(languageProvider.notifier).set(value);
      // Wait for the screen to rebuild in the new language, and say it in that language.
      await WidgetsBinding.instance.endOfFrame;
      if (!saved && context.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).settingsSaveFailed)));
      }
    }

    // Each language is named in itself, so anyone can find theirs.
    final options = [
      (LanguagePref.he, 'עברית'),
      (LanguagePref.en, 'English'),
      (LanguagePref.de, 'Deutsch'),
      (LanguagePref.es, 'Español'),
      (LanguagePref.pt, 'Português (Brasil)'),
      (LanguagePref.it, 'Italiano'),
      (LanguagePref.auto, l10n.settingsLanguageAuto),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(l10n.settingsLanguage, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(l10n.settingsLanguageHint, style: const TextStyle(color: Sunset.muted)),
          const SizedBox(height: 14),
          for (final (value, label) in options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                key: ValueKey('language-${value.name}'),
                tileColor: Colors.white,
                selected: value == current,
                selectedColor: Sunset.coralInk,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: value == current ? Sunset.coral : Colors.transparent, width: 2),
                ),
                title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                trailing: value == current ? const Icon(Icons.check_rounded, color: Sunset.coral) : null,
                onTap: () => choose(value),
              ),
            ),
          const SizedBox(height: 18),
          Text(l10n.settingsPrivacy, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          const AiImportSwitch(),
          const SizedBox(height: 10),
          const AiImportSwitch(places: true),
          const SizedBox(height: 10),
          const ShareUsageSwitch(),
          const SizedBox(height: 10),
          _Row(
            icon: Icons.block_rounded,
            title: l10n.blockedPeople,
            hint: l10n.blockedPeopleHint,
            onTap: () => context.push('/settings/blocked'),
          ),
          const SizedBox(height: 10),
          _Row(icon: Icons.description_outlined, title: l10n.terms, hint: l10n.termsHint, onTap: () => openTerms(l10n)),
          const SizedBox(height: 10),
          _Row(icon: Icons.lock_outline_rounded, title: l10n.privacyPolicy, hint: l10n.privacyPolicyHint, onTap: () => openPrivacyPolicy(l10n)),
          const SizedBox(height: 10),
          _Row(
            icon: Icons.delete_outline_rounded,
            title: l10n.deleteAccount,
            hint: l10n.deleteAccountHint,
            danger: true,
            onTap: () => context.push('/settings/delete-account'),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, required this.hint, required this.onTap, this.danger = false});

  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) => ListTile(
    tileColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    leading: Icon(icon, color: danger ? Sunset.coralInk : Sunset.violet),
    title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: danger ? Sunset.coralInk : Sunset.ink)),
    subtitle: Text(hint, style: const TextStyle(color: Sunset.muted)),
    trailing: const OnwardChevron(color: Sunset.muted),
    onTap: onTap,
  );
}
