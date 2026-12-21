import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';
import 'language.dart';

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
    final options = [(LanguagePref.he, 'עברית'), (LanguagePref.en, 'English'), (LanguagePref.auto, l10n.settingsLanguageAuto)];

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
        ],
      ),
    );
  }
}
