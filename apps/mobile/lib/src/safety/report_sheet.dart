import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/expenses.dart';
import '../data/models.dart';
import '../data/providers.dart';
import '../data/safety.dart';
import '../l10n.dart';
import '../theme.dart';
import 'block_sheet.dart';
import 'sheet_parts.dart';

/// Someone a report is about, who can also be blocked.
typedef ReportedPerson = ({String id, String name});

/// Asks what is wrong, sends the report, then thanks and offers to block [by]. True when they were
/// blocked too.
Future<bool> showReportSheet(
  BuildContext context, {
  required String tripId,
  required ReportKind kind,
  String? itemId,
  ReportedPerson? by,
}) async =>
    await showSafetySheet<bool>(context, ReportSheet(tripId: tripId, kind: kind, itemId: itemId, by: by)) ?? false;

class ReportSheet extends ConsumerStatefulWidget {
  const ReportSheet({super.key, required this.tripId, required this.kind, this.itemId, this.by});

  final String tripId;
  final ReportKind kind;
  final String? itemId;
  final ReportedPerson? by;

  @override
  ConsumerState<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<ReportSheet> {
  final _details = TextEditingController();
  ReportReason? _reason;
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(safetyActionsProvider)
          .report(tripId: widget.tripId, kind: widget.kind, itemId: widget.itemId, reason: _reason!, details: _details.text.trim());
      // The report is saved; the alert may fail without the person noticing.
      if (mounted) ref.read(webApiProvider).alertReports().ignore();
      HapticFeedback.mediumImpact();
      if (mounted) setState(() => _sent = true);
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.reportFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _block() async {
    final by = widget.by!;
    if (await showBlockSheet(context, userId: by.id, name: by.name) && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => _sent ? _thanks(context) : _form(context);

  Widget _form(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.reportTitle, style: sheetTitle),
        const SizedBox(height: 6),
        Text(l10n.reportPrivate, style: const TextStyle(fontSize: 15, height: 1.45, color: Sunset.muted)),
        const SizedBox(height: 14),
        for (final r in ReportReason.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              tileColor: Sunset.ground,
              selectedTileColor: Sunset.violetTint,
              selected: r == _reason,
              selectedColor: Sunset.ink,
              minTileHeight: 48,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(switch (r) {
                ReportReason.spam => l10n.reportSpam,
                ReportReason.harassment => l10n.reportHarassment,
                ReportReason.offensive => l10n.reportOffensive,
                ReportReason.impersonation => l10n.reportImpersonation,
                ReportReason.other => l10n.reportOther,
              }, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              trailing: r == _reason ? const Icon(Icons.check_rounded, color: Sunset.violet) : null,
              onTap: () => setState(() => _reason = r),
            ),
          ),
        const SizedBox(height: 6),
        TextField(
          controller: _details,
          minLines: 2,
          maxLines: 4,
          maxLength: 1000,
          buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
          decoration: InputDecoration(
            labelText: l10n.reportDetails,
            alignLabelWithHint: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 14),
        SheetError(_error),
        MainButton(label: l10n.reportSend, busy: _busy, onTap: _reason == null ? null : _send),
      ],
    );
  }

  Widget _thanks(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: CircleAvatar(
            radius: 36,
            backgroundColor: Sunset.mintTint,
            foregroundColor: Sunset.mintInk,
            child: Icon(Icons.check_rounded, size: 36),
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.reportSent, textAlign: TextAlign.center, style: sheetTitle),
        const SizedBox(height: 8),
        Text(l10n.reportSentBody, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.5, color: Sunset.muted)),
        const SizedBox(height: 20),
        if (widget.by case final by?) ...[
          ListTile(
            tileColor: Sunset.ground,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            leading: const Icon(Icons.block_rounded, color: Sunset.violet),
            title: Text(l10n.blockName(by.name), style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(l10n.blockNameHint, style: const TextStyle(color: Sunset.muted)),
            onTap: _block,
          ),
          const SizedBox(height: 10),
        ],
        MainButton(label: l10n.reportDone, onTap: () => Navigator.pop(context, false)),
      ],
    );
  }
}

/// "Report" in an item's details, for something another traveler added. Takes no room on the
/// user's own items and while they are the only one who was ever on the trip.
class ReportButton extends ConsumerWidget {
  const ReportButton({super.key, required this.tripId, required this.kind, required this.itemId, required this.userId});

  final String tripId;
  final ReportKind kind;
  final String itemId;

  /// Who added it, or null when that isn't known.
  final String? userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserIdProvider);
    final all = ref.watch(membersProvider(tripId)).value ?? const <Member>[];
    if (all.length < 2 || userId == me) return const SizedBox.shrink();
    final by = all.where((m) => m.userId == userId && !m.accountDeleted).firstOrNull;
    return TextButton.icon(
      onPressed: () => showReportSheet(
        context,
        tripId: tripId,
        kind: kind,
        itemId: itemId,
        by: by == null ? null : (id: by.userId, name: by.label(context.l10n)),
      ),
      style: TextButton.styleFrom(foregroundColor: Sunset.muted, minimumSize: const Size(48, 44)),
      icon: const Icon(Icons.flag_outlined, size: 20),
      label: Text(context.l10n.reportContent, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}
