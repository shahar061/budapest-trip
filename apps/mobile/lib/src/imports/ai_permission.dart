import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../data/web_api.dart';
import '../l10n.dart';
import '../settings/settings_screen.dart' show openPrivacyPolicy;
import '../theme.dart';

/// Whether the signed-in person agreed that outside AI reads their imports. It belongs to the
/// account (user_settings.ai_import_allowed_at), and the server refuses imports without it.
class AiPermission extends AsyncNotifier<bool> {
  AiPermission() : column = 'ai_import_allowed_at';

  /// The same for writing about the places in their trips, asked and taken back on its own.
  AiPermission.places() : column = 'ai_places_allowed_at';

  /// Where the answer is, in user_settings.
  final String column;

  @override
  Future<bool> build() async {
    final db = ref.watch(supabaseProvider);
    if (db.auth.currentUser == null) return false;
    final row = await db.from('user_settings').select(column).maybeSingle();
    return row?[column] != null;
  }

  /// Saves the answer to the account. Throws a worded error when it can't: an answer kept only on
  /// the phone would not count.
  Future<void> set(bool allowed) async {
    final db = ref.read(supabaseProvider);
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      await db.from('user_settings').upsert({
        'user_id': db.auth.currentUser!.id,
        column: allowed ? now : null,
        'updated_at': now,
      });
    } catch (_) {
      throw WebApiException((l10n) => l10n.aiPermissionFailed);
    }
    if (ref.mounted) state = AsyncData(allowed);
  }
}

final aiPermissionProvider = AsyncNotifierProvider.autoDispose<AiPermission, bool>(AiPermission.new, retry: (_, _) => null);
final aiPlacesPermissionProvider = AsyncNotifierProvider.autoDispose<AiPermission, bool>(AiPermission.places, retry: (_, _) => null);

/// Runs [start], which begins an import. When the server says the person hasn't agreed to AI yet,
/// asks them, saves a yes and starts again. Null when they answered "not now": nothing was sent.
Future<String?> importWithPermission(BuildContext context, Future<String> Function() start) async {
  // Nothing on these screens watches the permission, so it would be disposed before the answer
  // comes. Listened to on the app's container, not [ref]: the screen may close meanwhile.
  final permission = ProviderScope.containerOf(context, listen: false).listen(aiPermissionProvider.notifier, (_, _) {});
  try {
    try {
      return await start();
    } on WebApiException catch (e) {
      if (e.code != aiPermissionCode || !context.mounted) rethrow;
    }
    if (!await showAiPermissionSheet(context, allow: context.l10n.aiAskAllowAndFind)) return null;
    await permission.read().set(true);
    return await start();
  } finally {
    permission.close();
  }
}

/// Asks before anything goes to outside AI. True only when they tapped [allow].
/// With [places], asks about describing places rather than about imports.
Future<bool> showAiPermissionSheet(BuildContext context, {required String allow, bool places = false}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Sunset.ground,
      builder: (context) => AiPermissionSheet(allow: allow, places: places),
    ) ??
    false;

/// What is sent, who gets it and what isn't sent. Keep it true to extract.ts and about.ts on the
/// server and to the privacy policy.
class AiPermissionSheet extends StatelessWidget {
  const AiPermissionSheet({super.key, required this.allow, this.places = false});

  final String allow;
  final bool places;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const CircleAvatar(backgroundColor: Sunset.sun, foregroundColor: Sunset.ink, child: Icon(Icons.auto_awesome_rounded)),
              const SizedBox(width: 12),
              Expanded(child: Text(places ? l10n.aiPlacesTitle : l10n.aiAskTitle, style: Theme.of(context).textTheme.headlineMedium)),
            ],
          ),
          const SizedBox(height: 10),
          Text(places ? l10n.aiPlacesIntro : l10n.aiAskIntro, style: const TextStyle(color: Sunset.muted, height: 1.4)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
            child: Column(
              spacing: 14,
              children: [
                _Fact(icon: Icons.send_rounded, color: Sunset.ink, tint: Sunset.sunTint, title: l10n.aiAskWhat, body: places ? l10n.aiPlacesWhatBody : l10n.aiAskWhatBody),
                _Fact(icon: Icons.cloud_outlined, color: Sunset.violet, tint: Sunset.violetTint, title: l10n.aiAskWho, body: l10n.aiAskWhoBody),
                _Fact(icon: Icons.person_off_outlined, color: Sunset.mintInk, tint: Sunset.mintTint, title: l10n.aiAskNot, body: l10n.aiAskNotBody),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(allow)),
          const SizedBox(height: 10),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Sunset.ink,
              side: const BorderSide(color: Sunset.line, width: 1.5),
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              textStyle: Theme.of(context).textTheme.titleMedium,
            ),
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.aiAskNotNow),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.aiAskOnce,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Sunset.muted, fontSize: 13),
          ),
          TextButton(onPressed: () => openPrivacyPolicy(l10n), child: Text(l10n.privacyPolicy)),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.color, required this.tint, required this.title, required this.body});

  final IconData icon;
  final Color color;
  final Color tint;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(13)),
        child: Icon(icon, size: 20, color: color),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(body, style: const TextStyle(color: Sunset.muted, height: 1.4)),
          ],
        ),
      ),
    ],
  );
}

/// After "not now": nothing left the app, and what they can still do.
class AiDeclinedNote extends StatelessWidget {
  const AiDeclinedNote({super.key});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(color: Sunset.sunTint, borderRadius: BorderRadius.circular(18)),
    child: Text.rich(
      TextSpan(
        text: '${context.l10n.aiDeclinedTitle} ',
        style: const TextStyle(fontWeight: FontWeight.w700),
        children: [
          TextSpan(
            text: context.l10n.aiDeclinedBody,
            style: const TextStyle(fontWeight: FontWeight.w400),
          ),
        ],
      ),
      style: const TextStyle(height: 1.4),
    ),
  );
}

/// The permission in Settings. Turning it on asks the same question; turning it off needs none.
class AiImportSwitch extends ConsumerStatefulWidget {
  const AiImportSwitch({super.key, this.places = false});

  /// The permission to describe places, instead of the one for imports.
  final bool places;

  @override
  ConsumerState<AiImportSwitch> createState() => _AiImportSwitchState();
}

class _AiImportSwitchState extends ConsumerState<AiImportSwitch> {
  bool _saving = false;

  AsyncNotifierProvider<AiPermission, bool> get _permission =>
      widget.places ? aiPlacesPermissionProvider : aiPermissionProvider;

  Future<void> _set(bool allowed) async {
    if (allowed && !await showAiPermissionSheet(context, allow: context.l10n.aiAskAllow, places: widget.places)) return;
    if (!mounted) return;
    HapticFeedback.selectionClick();
    setState(() => _saving = true);
    try {
      await ref.read(_permission.notifier).set(allowed);
    } on WebApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.text(context.l10n))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Unknown while loading or offline: shown off and not tappable.
    final allowed = ref.watch(_permission).value;
    return SwitchListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      secondary: const Icon(Icons.auto_awesome_rounded, color: Sunset.violet),
      title: Text(widget.places ? context.l10n.settingsAiPlaces : context.l10n.settingsAiImport, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(widget.places ? context.l10n.settingsAiPlacesHint : context.l10n.settingsAiImportHint, style: const TextStyle(color: Sunset.muted)),
      activeTrackColor: Sunset.coralInk,
      value: allowed ?? false,
      onChanged: allowed == null || _saving ? null : _set,
    );
  }
}
