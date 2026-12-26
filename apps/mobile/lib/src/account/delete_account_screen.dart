import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_service.dart';
import '../data/errors.dart';
import '../data/web_api.dart';
import '../theme.dart';
import '../travelers/traveler_faces.dart';
import '../trips/trip_removal.dart' show confirmSheet;
import '../widgets/async_view.dart';
import 'account_deletion.dart';

/// Deleting the account: what happens to each shared trip the user organizes, what is deleted and
/// what stays, then a last confirmation.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  /// The trips to delete for everyone.
  final _drop = <String>{};

  /// New organizers picked by hand; the others go to whoever joined first.
  final _heirs = <String, String>{};
  bool _busy = false;

  Heir _heir(SharedTrip t) => t.members.firstWhere((m) => m.id == _heirs[t.id], orElse: () => t.members.first);

  Future<void> _delete(DeletionPreview preview) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmSheet(
      context,
      icon: Icons.delete_outline_rounded,
      title: l10n.deleteAccountTitle,
      body: l10n.deleteAccountBody,
      action: l10n.deleteAccountForever,
    );
    if (ok != true || !mounted) return;
    // The root messenger: it outlives this screen, which closes when the account is gone.
    final messenger = ScaffoldMessenger.of(context);
    void say(String text, {int seconds = 5}) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(duration: Duration(seconds: seconds), content: Text(text)));

    setState(() => _busy = true);
    try {
      final appleRevoked = await ref.read(accountDeletionProvider).delete({
        for (final t in preview.shared) t.id: _drop.contains(t.id) ? null : _heir(t).id,
      });
      HapticFeedback.mediumImpact();
      say(appleRevoked ? l10n.deleteAccountDone : l10n.deleteAccountDoneApple, seconds: appleRevoked ? 5 : 12);
    } on SignInCancelled {
      // They closed Apple's sheet: nothing was deleted.
    } on WebApiException catch (e) {
      if (e.code == 'choices_outdated') ref.invalidate(deletionPreviewProvider);
      say(e.text(l10n));
    } catch (e) {
      say(errorText(e is AppException ? e : _Failed(), l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickHeir(SharedTrip t) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Sunset.ground,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text(AppLocalizations.of(sheet).deleteAccountPickHeir(t.name), style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: 14),
            for (final (i, m) in t.members.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  leading: TravelerFace(name: m.name, index: i, size: 40),
                  title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: m.id == _heir(t).id ? const Icon(Icons.check_rounded, color: Sunset.coral) : null,
                  onTap: () => Navigator.pop(sheet, m.id),
                ),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _heirs[t.id] = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final preview = ref.watch(deletionPreviewProvider);
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.deleteAccount, style: const TextStyle(fontWeight: FontWeight.w800))),
        bottomNavigationBar: preview.value == null
            ? null
            : SafeArea(
                minimum: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: FilledButton(
                  onPressed: _busy ? null : () => _delete(preview.value!),
                  style: FilledButton.styleFrom(backgroundColor: Sunset.coralInk),
                  child: _busy
                      ? Semantics(
                          label: l10n.deleteAccountBusy,
                          child: const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
                        )
                      : Text(l10n.deleteAccountContinue),
                ),
              ),
        body: AsyncView(
          value: preview,
          onRetry: () => ref.invalidate(deletionPreviewProvider),
          builder: (p) => IgnorePointer(
            ignoring: _busy,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                if (p.shared.isNotEmpty) ...[
                  Text(l10n.deleteAccountShared, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  for (final t in p.shared)
                    _TripChoice(
                      trip: t,
                      heir: _heir(t),
                      drop: _drop.contains(t.id),
                      onDrop: (drop) => setState(() => drop ? _drop.add(t.id) : _drop.remove(t.id)),
                      onChange: t.members.length > 1 ? () => _pickHeir(t) : null,
                    ),
                  const SizedBox(height: 6),
                ],
                _Summary(preview: p),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A failure without words of its own.
class _Failed extends AppException {
  @override
  String text(AppLocalizations l10n) => l10n.deleteAccountFailed;
}

/// One shared trip: goes on with a new organizer, or is deleted for everyone.
class _TripChoice extends StatelessWidget {
  const _TripChoice({required this.trip, required this.heir, required this.drop, required this.onDrop, required this.onChange});

  final SharedTrip trip;
  final Heir heir;
  final bool drop;
  final ValueChanged<bool> onDrop;

  /// Null when there is only one person to hand it to.
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget half(String label, {required bool value}) {
      final on = drop == value;
      return Expanded(
        child: Semantics(
          inMutuallyExclusiveGroup: true,
          checked: on,
          button: true,
          child: Material(
            color: !on ? Colors.transparent : (value ? Sunset.coralInk : Sunset.sun),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                HapticFeedback.selectionClick();
                onDrop(value);
              },
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w700, color: on && value ? Colors.white : Sunset.ink),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(trip.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              const SizedBox(width: 12),
              Text(l10n.deleteAccountPeople(trip.members.length + 1), style: const TextStyle(color: Sunset.muted)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: Sunset.ground, borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                half(l10n.deleteAccountKeepTrip, value: false),
                const SizedBox(width: 4),
                half(l10n.deleteAccountDropTrip, value: true),
              ],
            ),
          ),
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: drop
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(l10n.deleteAccountDropHint, style: const TextStyle(color: Sunset.coralInk)),
                  )
                : Row(
                    children: [
                      TravelerFace(name: heir.name, index: trip.members.indexOf(heir), size: 32),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.deleteAccountHeir(heir.name), style: const TextStyle(fontWeight: FontWeight.w600))),
                      if (onChange != null)
                        TextButton(
                          onPressed: onChange,
                          style: TextButton.styleFrom(foregroundColor: Sunset.violet, minimumSize: const Size(48, 44)),
                          child: Text(l10n.deleteAccountChange, style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// What is deleted for good, and what stays on the shared trips.
class _Summary extends StatelessWidget {
  const _Summary({required this.preview});

  final DeletionPreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gone = [
      l10n.deleteAccountGoneAccount,
      if (preview.ownTrips > 0) l10n.deleteAccountGoneTrips(preview.ownTrips),
      if (preview.documents > 0) l10n.deleteAccountGoneDocuments(preview.documents),
    ];
    Widget line(IconData icon, Color bg, Color fg, String title, String body) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, size: 20, color: fg),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(body, style: const TextStyle(height: 1.4, color: Sunset.muted)),
            ],
          ),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Column(
        children: [
          line(Icons.delete_outline_rounded, Sunset.coralTint, Sunset.coralInk, l10n.deleteAccountGone, gone.join(l10n.listComma)),
          const SizedBox(height: 14),
          line(Icons.person_off_outlined, Sunset.violetTint, Sunset.violet, l10n.deleteAccountStays, l10n.deleteAccountStaysBody),
        ],
      ),
    );
  }
}
