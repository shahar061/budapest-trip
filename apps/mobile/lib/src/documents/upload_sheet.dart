import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/documents.dart';
import '../data/models.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/category.dart';
import 'documents_screen.dart';

/// Opens the upload form. [preset] fills it in for a hotel's confirmation (from לינה).
Future<void> showUploadSheet(BuildContext context, {required String tripId, required Trip trip, UploadPreset? preset}) =>
    showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  backgroundColor: Sunset.ground,
  builder: (context) => UploadSheet(tripId: tripId, trip: trip, preset: preset),
);

/// A document that belongs to a hotel: its kind, title, day and link are filled in.
class UploadPreset {
  const UploadPreset({required this.stayId, required this.title, required this.day});
  final String stayId;
  final String title;
  final DateTime day;
}

/// Pick a PDF or photo from the phone, name it, and upload it to the trip's wallet.
class UploadSheet extends ConsumerStatefulWidget {
  const UploadSheet({super.key, required this.tripId, required this.trip, this.preset});

  final String tripId;
  final Trip trip;
  final UploadPreset? preset;

  @override
  ConsumerState<UploadSheet> createState() => _UploadSheetState();
}

class _UploadSheetState extends ConsumerState<UploadSheet> {
  late final _title = TextEditingController(text: widget.preset?.title ?? '');
  PlatformFile? _file;
  int? _size;
  late DocumentKind _kind = widget.preset == null ? DocumentKind.flight : DocumentKind.lodging;
  late DateTime? _day = widget.preset?.day;
  bool _sensitive = false;
  bool _offline = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'heic', 'webp'],
    );
    if (file == null) return;
    final size = await file.length();
    if (!mounted) return;
    setState(() {
      _file = file;
      _size = size;
      _error = (size ?? 0) > documentMaxBytes ? context.l10n.errDocTooBig : null;
      if (_title.text.trim().isEmpty) {
        final dot = file.name.lastIndexOf('.');
        _title.text = dot > 0 ? file.name.substring(0, dot) : file.name;
      }
    });
  }

  Future<void> _upload() async {
    final file = _file;
    if (file == null) {
      setState(() => _error = context.l10n.docPickFile);
      return;
    }
    if (_title.text.trim().isEmpty) {
      setState(() => _error = context.l10n.docNeedsName);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(docFilesProvider).upload(
        tripId: widget.tripId,
        bytes: await file.readAsBytes(),
        fileName: file.name,
        kind: _kind,
        title: _title.text,
        relevantOn: _day,
        isSensitive: _sensitive,
        availableOffline: _offline,
        stayId: widget.preset?.stayId,
      );
      ref.invalidate(documentsProvider(widget.tripId));
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context);
    } on DocumentException catch (e) {
      if (mounted) setState(() => _error = e.text(context.l10n));
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.docUploadFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const label = TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Sunset.muted);
    final file = _file;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.docNew, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 14),
            Material(
              color: file == null ? Sunset.coralTint : Colors.white,
              borderRadius: BorderRadius.circular(Sunset.radius),
              child: InkWell(
                borderRadius: BorderRadius.circular(Sunset.radius),
                onTap: _busy ? null : _pick,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Sunset.coral,
                        foregroundColor: Colors.white,
                        child: Icon(file == null ? Icons.attach_file_rounded : Icons.check_rounded),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              file?.name ?? context.l10n.docChoose,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            Text(
                              file == null ? context.l10n.docTypes : [formatBytes(_size), context.l10n.docReplace].nonNulls.join(' · '),
                              style: const TextStyle(color: Sunset.muted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _title,
              maxLength: 200,
              decoration: fieldDecoration(context.l10n.docName).copyWith(counterText: ''),
            ),
            const SizedBox(height: 14),
            Text(context.l10n.docType, style: label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in DocumentKind.values)
                  PillChip(
                    label: k.one(context.l10n),
                    icon: docLook(k).icon,
                    selected: _kind == k,
                    onTap: () => setState(() {
                      _kind = k;
                      if (k == DocumentKind.passport) _sensitive = true;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(context.l10n.docWhichDay, style: label),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: PillChip(label: context.l10n.docNoDate, selected: _day == null, onTap: () => setState(() => _day = null)),
                  ),
                  for (final (i, d) in widget.trip.days.indexed)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: PillChip(
                        label: context.l10n.noteDayChip(i + 1, DateFormat('d.M').format(d)),
                        selected: _day != null && sameDay(d, _day!),
                        onTap: () => setState(() => _day = d),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: Column(
                children: [
                  SwitchListTile(
                    value: _offline,
                    onChanged: (v) => setState(() => _offline = v),
                    activeThumbColor: Colors.white,
                    activeTrackColor: Sunset.mint,
                    title: Text(context.l10n.docKeep, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(context.l10n.docOnPhoneHint),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF6E6E0)),
                  SwitchListTile(
                    value: _sensitive,
                    onChanged: (v) => setState(() => _sensitive = v),
                    activeThumbColor: Colors.white,
                    activeTrackColor: Sunset.violet,
                    title: Text(context.l10n.docSensitive, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(context.l10n.docSensitiveHint),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy || file == null ? null : _upload,
              icon: const Icon(Icons.upload_rounded),
              label: Text(_busy ? context.l10n.docUploading : context.l10n.docUpload),
            ),
          ],
        ),
      ),
    );
  }
}
