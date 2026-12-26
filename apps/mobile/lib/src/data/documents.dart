import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import 'errors.dart';
import 'models.dart';
import 'offline_cache.dart';
import 'providers.dart';

const _bucket = 'documents';

/// Largest file the `documents` bucket accepts (its file_size_limit).
const documentMaxBytes = 20 * 1024 * 1024;

/// The trip's documents (metadata; the files are in Storage).
final documentsProvider = FutureProvider.autoDispose.family<List<TripDocument>, String>((ref, tripId) {
  final db = ref.watch(supabaseProvider);
  return readThrough(
    ref,
    user: userIdOf(db),
    key: 'documents-$tripId',
    fetch: () => db.from('documents').select(TripDocument.columns).eq('trip_id', tripId).order('created_at'),
    parse: (json) => rowsOf(json, TripDocument.fromJson),
  );
});

final docFilesProvider = Provider<DocFiles>((ref) => DocFiles(ref.watch(supabaseProvider)));

/// Ids of the trip's documents kept on this phone. Reading it also brings the phone in line with
/// the shared "available offline" flags: new ones are downloaded, unflagged ones removed.
final offlineDocsProvider = FutureProvider.autoDispose.family<Set<String>, String>((ref, tripId) async {
  final docs = await ref.watch(documentsProvider(tripId).future);
  return ref.watch(docFilesProvider).sync(docs);
});

class DocumentException extends AppException {
  const DocumentException(this._text);
  final String Function(AppLocalizations l10n) _text;

  @override
  String text(AppLocalizations l10n) => _text(l10n);
}

/// The MIME type the web app would store for a file name.
String? mimeOf(String name) => switch (name.split('.').last.toLowerCase()) {
  'pdf' => 'application/pdf',
  'jpg' || 'jpeg' => 'image/jpeg',
  'png' => 'image/png',
  'heic' => 'image/heic',
  'webp' => 'image/webp',
  'gif' => 'image/gif',
  _ => null,
};

String extOf(String name) {
  final m = RegExp(r'\.([a-z0-9]{1,8})$', caseSensitive: false).firstMatch(name);
  return m == null ? '' : '.${m[1]!.toLowerCase()}';
}

String? formatBytes(int? n) {
  if (n == null || n == 0) return null;
  if (n < 1024 * 1024) return '${(n / 1024).round().clamp(1, 1024)}KB';
  return '${(n / 1024 / 1024).toStringAsFixed(1)}MB';
}

/// Document files: upload, delete, the phone's offline copies, and opening a file in the phone's
/// own viewer.
class DocFiles {
  DocFiles(this._db);

  final SupabaseClient _db;
  static const _opener = MethodChannel('trips/files');

  Future<Directory> _offlineDir() async {
    final dir = Directory('${(await getApplicationSupportDirectory()).path}/documents');
    await dir.create(recursive: true);
    return dir;
  }

  Future<File> _offlineFile(TripDocument doc) async => File('${(await _offlineDir()).path}/${doc.id}${extOf(doc.storagePath)}');

  /// Downloads flagged documents that aren't on the phone yet, removes copies no longer flagged,
  /// and returns the ids kept. A failed download is left for the next sync.
  Future<Set<String>> sync(List<TripDocument> docs) async {
    final dir = await _offlineDir();
    final kept = <String>{};
    final wanted = {for (final d in docs.where((d) => d.availableOffline)) d.id: d};
    final mine = {for (final d in docs) d.id};
    await for (final f in dir.list()) {
      if (f is! File) continue;
      final id = f.uri.pathSegments.last.split('.').first;
      // Only touch this trip's files; other trips keep theirs.
      if (!mine.contains(id)) continue;
      if (wanted.containsKey(id)) {
        kept.add(id);
      } else {
        await f.delete();
      }
    }
    for (final doc in wanted.values.where((d) => !kept.contains(d.id))) {
      try {
        final bytes = await _db.storage.from(_bucket).download(doc.storagePath);
        await (await _offlineFile(doc)).writeAsBytes(bytes, flush: true);
        kept.add(doc.id);
      } catch (_) {
        // No connection: try again next time.
      }
    }
    return kept;
  }

  /// Removes every copy on the phone.
  Future<void> clear() async {
    for (final root in [await getApplicationSupportDirectory(), await getTemporaryDirectory()]) {
      final dir = Directory('${root.path}/documents');
      if (await dir.exists()) await dir.delete(recursive: true);
    }
  }

  /// Opens the document in the phone's viewer: the offline copy when there is one, else a fresh
  /// download into the cache.
  Future<void> open(TripDocument doc) async {
    var file = await _offlineFile(doc);
    if (!file.existsSync()) {
      final List<int> bytes;
      try {
        bytes = await _db.storage.from(_bucket).download(doc.storagePath);
      } catch (_) {
        throw DocumentException((l10n) => l10n.errDocOffline);
      }
      final tmp = Directory('${(await getTemporaryDirectory()).path}/documents');
      await tmp.create(recursive: true);
      file = File('${tmp.path}/${_safeName(doc)}');
      await file.writeAsBytes(bytes, flush: true);
    }
    final opened = await _opener.invokeMethod<bool>('open', {'path': file.path, 'mime': doc.mimeType ?? mimeOf(doc.storagePath)});
    if (opened != true) throw DocumentException((l10n) => l10n.errDocNoApp);
  }

  /// A readable file name for the viewer's title bar.
  static String _safeName(TripDocument doc) {
    final base = doc.title.replaceAll(RegExp(r'[\\/:*?"<>|\n]'), ' ').trim();
    return '${base.isEmpty ? doc.id : base}${extOf(doc.storagePath)}';
  }

  /// Uploads straight to the private bucket with the user's session (storage policies check the
  /// `<trip_id>/` prefix), then adds the row, as the web app does.
  Future<void> upload({
    required String tripId,
    required Uint8List bytes,
    required String fileName,
    required DocumentKind kind,
    required String title,
    DateTime? relevantOn,
    bool isSensitive = false,
    bool availableOffline = false,
    String? stayId,
  }) async {
    final size = bytes.length;
    if (size > documentMaxBytes) throw DocumentException((l10n) => l10n.errDocTooBig);
    final id = _uuid();
    final path = '$tripId/$id${extOf(fileName)}';
    final mime = mimeOf(fileName);
    await _db.storage.from(_bucket).uploadBinary(path, bytes, fileOptions: FileOptions(contentType: mime));
    try {
      await _db.from('documents').insert({
        'id': id,
        'trip_id': tripId,
        'kind': kind.name,
        'title': title.trim(),
        'storage_path': path,
        'mime_type': mime,
        'size_bytes': size,
        'relevant_on': relevantOn == null ? null : isoDay(relevantOn),
        'is_sensitive': isSensitive,
        'available_offline': availableOffline,
        'stay_id': ?stayId,
        'uploaded_by': _db.auth.currentUser?.id,
      });
    } catch (_) {
      await _db.storage.from(_bucket).remove([path]);
      rethrow;
    }
  }

  Future<void> setOffline(TripDocument doc, bool on) => _db.from('documents').update({'available_offline': on}).eq('id', doc.id);

  Future<void> delete(TripDocument doc) async {
    await _db.from('documents').delete().eq('id', doc.id);
    await _db.storage.from(_bucket).remove([doc.storagePath]);
    final local = await _offlineFile(doc);
    if (local.existsSync()) await local.delete();
  }
}

/// A random v4 UUID, so the file's path and the row share one id.
String _uuid() {
  final r = Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}
