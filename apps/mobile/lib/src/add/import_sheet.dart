import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/maps_link.dart';
import '../data/providers.dart';
import '../data/errors.dart';
import '../imports/ai_permission.dart';
import '../imports/import_allowance.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/category.dart';
import 'add_place_sheet.dart';

/// Same limits as the web app (PASTED_TEXT_MIN/MAX in packages/core).
const _textMin = 80;
const _textMax = 30000;

/// What the sheet answers when the person chose to add a place by hand instead.
const _byHand = '';

/// Opens the import sheet. Once an import starts it goes to that import's screen.
Future<void> showImportSheet(BuildContext context, String tripId) async {
  final id = await showModalBottomSheet<String>(
    context: context,
    // Over the bottom bar, not under it.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: Sunset.ground,
    builder: (context) => ImportSheet(tripId: tripId),
  );
  if (id == null || !context.mounted) return;
  if (id == _byHand) {
    await showAddPlaceSheet(context, tripId);
    return;
  }
  context.push('/t/$tripId/imports/$id');
}

/// Paste a TikTok, Instagram or article link (or the text itself) and the web app's pipeline
/// reads it for places.
class ImportSheet extends ConsumerStatefulWidget {
  const ImportSheet({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<ImportSheet> createState() => _ImportSheetState();
}

class _ImportSheetState extends ConsumerState<ImportSheet> {
  final _input = TextEditingController();
  bool _asText = false;
  bool _sending = false;
  String? _error;

  /// They answered "not now" to the AI question.
  bool _declined = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// Fills the box from the clipboard. Only on a tap: iOS asks before every paste.
  Future<void> _pasteFromClipboard() async {
    final clip = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim() ?? '';
    if (!mounted || clip.isEmpty) return;
    setState(() => _input.text = clip);
  }

  Future<void> _send() async {
    final value = _input.text.trim();
    if (_asText ? value.length < _textMin : !isWebLink(value)) {
      setState(() => _error = _asText ? context.l10n.importTextShort(_textMin) : context.l10n.notALink);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final api = ref.read(webApiProvider);
      final id = await importWithPermission(
        context,
        ref,
        () => _asText
            ? api.importText(widget.tripId, value.substring(0, value.length.clamp(0, _textMax)))
            : api.importLink(widget.tripId, value),
      );
      if (id == null) {
        if (mounted) setState(() => _declined = true);
        return;
      }
      ref.invalidate(importsProvider(widget.tripId));
      ref.invalidate(importAllowanceProvider(widget.tripId));
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context, id);
    } catch (e) {
      // The last free import may have gone to someone else on the trip.
      ref.invalidate(importAllowanceProvider(widget.tripId));
      if (mounted) setState(() => _error = errorText(e, context.l10n));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final spent = ref.watch(importAllowanceProvider(widget.tripId)).value?.left == 0;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const CircleAvatar(backgroundColor: Sunset.sun, foregroundColor: Sunset.ink, child: Icon(Icons.auto_awesome_rounded)),
                const SizedBox(width: 12),
                Expanded(child: Text(_asText ? context.l10n.importTextTitle : context.l10n.importLinkTitle, style: text.headlineMedium)),
              ],
            ),
            if (!spent && !_declined) ...[
              const SizedBox(height: 8),
              Text(
                _asText ? context.l10n.importTextIntro : context.l10n.importLinkIntro,
                style: const TextStyle(color: Sunset.muted, height: 1.4),
              ),
            ],
            const SizedBox(height: 14),
            ImportAllowanceBanner(tripId: widget.tripId, padding: const EdgeInsets.only(bottom: 14)),
            if (spent)
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, _byHand),
                icon: const Icon(Icons.place_rounded),
                label: Text(context.l10n.importByHand),
              )
            else ...[
              if (_declined) const AiDeclinedNote(),
              TextField(
                controller: _input,
                autofocus: true,
                keyboardType: _asText ? TextInputType.multiline : TextInputType.url,
                textDirection: _asText ? null : TextDirection.ltr,
                minLines: _asText ? 5 : 1,
                maxLines: _asText ? 10 : 1,
                textInputAction: _asText ? TextInputAction.newline : TextInputAction.go,
                onSubmitted: _asText ? null : (_) => _send(),
                decoration: fieldDecoration(
                  _asText ? context.l10n.importTextHint : 'https://',
                  prefixIcon: _asText ? null : const Icon(Icons.link_rounded),
                  suffixIcon: IconButton(tooltip: context.l10n.importPaste, icon: const Icon(Icons.content_paste_rounded), onPressed: _pasteFromClipboard),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => setState(() {
                    _asText = !_asText;
                    _error = null;
                    _input.clear();
                  }),
                  child: Text(_asText ? context.l10n.importHaveLink : context.l10n.importNoLink),
                ),
              ),
              if (_error != null) ...[
                Text(
                  _error!,
                  style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 6),
              FilledButton.icon(
                onPressed: _sending ? null : _send,
                icon: const Icon(Icons.auto_awesome_rounded),
                label: Text(_sending ? context.l10n.sending : context.l10n.importFind),
              ),
              if (_declined) ...[
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: _sending ? null : () => Navigator.pop(context, _byHand),
                  icon: const Icon(Icons.place_rounded),
                  label: Text(context.l10n.importByHand),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
