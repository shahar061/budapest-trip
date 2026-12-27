import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../data/providers.dart';
import '../theme.dart';

/// Email and password, for App Store and Google Play reviewers: they can't use a Google or Apple
/// account of ours, because those ask for a second step on a phone.
Future<void> showReviewerSignIn(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Sunset.ground,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => const _ReviewerSheet(),
    );

class _ReviewerSheet extends ConsumerStatefulWidget {
  const _ReviewerSheet();

  @override
  ConsumerState<_ReviewerSheet> createState() => _ReviewerSheetState();
}

class _ReviewerSheetState extends ConsumerState<_ReviewerSheet> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _email.text.trim().isEmpty || _password.text.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).signInWithPassword(_email.text, _password.text);
      // The router leaves the sign-in screen by itself; this only takes the sheet away.
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = AppLocalizations.of(context).signInFailed(e is AuthException ? e.message : '$e');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    InputDecoration field(String label) =>
        InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)));
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 28, 24, 24 + MediaQuery.viewInsetsOf(context).bottom + MediaQuery.paddingOf(context).bottom),
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.signInReviewer, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 20)),
            const SizedBox(height: 18),
            TextField(
              controller: _email,
              textDirection: TextDirection.ltr,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [AutofillHints.username],
              decoration: field(l10n.signInEmail),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              textDirection: TextDirection.ltr,
              obscureText: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _submit(),
              decoration: field(l10n.signInPassword),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Sunset.coralInk)),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _busy ? null : _submit,
              style: FilledButton.styleFrom(backgroundColor: Sunset.coralInk),
              child: Text(l10n.signInSubmit),
            ),
          ],
        ),
      ),
    );
  }
}
