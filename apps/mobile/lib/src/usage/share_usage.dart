import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n.dart';
import '../notifications/countdown_service.dart' show prefsProvider;
import '../theme.dart';
import 'crash_reports.dart';

const _key = 'usage.shared';

/// Whether this phone sends usage counts and crash reports. On until the person turns it off.
bool sharesUsage(SharedPreferences prefs) => prefs.getBool(_key) ?? true;

/// The switch, kept on the phone: it must also hold before signing in.
class ShareUsage extends Notifier<bool> {
  @override
  bool build() => sharesUsage(ref.watch(prefsProvider));

  Future<void> set(bool on) async {
    state = on;
    await ref.read(prefsProvider).setBool(_key, on);
    await (on ? startCrashReports() : stopCrashReports());
  }
}

final shareUsageProvider = NotifierProvider<ShareUsage, bool>(ShareUsage.new);

/// The switch in Settings.
class ShareUsageSwitch extends ConsumerWidget {
  const ShareUsageSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SwitchListTile(
    tileColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    secondary: const Icon(Icons.insights_rounded, color: Sunset.violet),
    title: Text(context.l10n.settingsShareUsage, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(context.l10n.settingsShareUsageHint, style: const TextStyle(color: Sunset.muted)),
    activeTrackColor: Sunset.coralInk,
    value: ref.watch(shareUsageProvider),
    onChanged: (on) {
      HapticFeedback.selectionClick();
      unawaited(ref.read(shareUsageProvider.notifier).set(on));
    },
  );
}
