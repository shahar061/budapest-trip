import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../l10n/app_localizations.dart';
import '../usage/crash_reports.dart';
import 'errors.dart';

/// The last rows each screen read, kept on the phone so the schedule, pool, stays, expenses and
/// documents open without signal. Each signed-in user has their own folder.
class OfflineCache {
  OfflineCache({Future<Directory> Function()? root}) : _root = root ?? _defaultRoot;

  final Future<Directory> Function() _root;

  static Future<Directory> _defaultRoot() async => Directory('${(await getApplicationSupportDirectory()).path}/cache');

  Future<File> _file(String user, String key) async {
    final dir = Directory('${(await _root()).path}/${_safe(user)}');
    await dir.create(recursive: true);
    return File('${dir.path}/${_safe(key)}.json');
  }

  static String _safe(String s) => s.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');

  Future<Object?> read(String user, String key) async {
    try {
      final f = await _file(user, key);
      if (!await f.exists()) return null;
      return jsonDecode(await f.readAsString());
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String user, String key, Object? json) async {
    try {
      final f = await _file(user, key);
      // Written beside and renamed, so a crash mid-write never leaves half a file.
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(jsonEncode(json), flush: true);
      await tmp.rename(f.path);
    } catch (_) {
      // A full disk only costs the offline copy.
    }
  }

  /// Removes one trip's copies, when the user is no longer on it.
  Future<void> removeTrip(String user, String tripId) async {
    try {
      final dir = Directory('${(await _root()).path}/${_safe(user)}');
      if (!await dir.exists()) return;
      await for (final f in dir.list()) {
        if (f is File && f.path.contains(_safe(tripId))) await f.delete();
      }
    } catch (_) {}
  }

  /// Removes everything kept for [user], on sign-out.
  Future<void> clear(String user) async {
    try {
      final dir = Directory('${(await _root()).path}/${_safe(user)}');
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {}
  }
}

/// The trip can't be read any more though the connection works: the user was removed from it, or it
/// was deleted.
class TripGoneException extends AppException {
  const TripGoneException(this.tripId);

  final String tripId;

  @override
  String text(AppLocalizations l10n) => l10n.errTripGone;
}

final offlineCacheProvider = Provider<OfflineCache>((ref) => OfflineCache());

/// True while the app shows saved rows because the last read failed; false after a read works.
class OfflineStatus extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool offline) {
    if (state != offline) state = offline;
  }
}

final offlineProvider = NotifierProvider<OfflineStatus, bool>(OfflineStatus.new);

/// How long a read may take before the saved copy is shown instead. Weak signal abroad often
/// hangs rather than fails.
const readTimeout = Duration(seconds: 10);

/// Reads rows from Supabase and saves them; when the read fails or times out, returns the rows
/// saved last time instead (and marks the app offline). Without a saved copy the error stands.
Future<T> readThrough<T>(
  Ref ref, {
  required String? user,
  required String key,
  required Future<Object?> Function() fetch,
  required T Function(Object? json) parse,
}) async {
  final cache = ref.read(offlineCacheProvider);
  final status = ref.read(offlineProvider.notifier);
  // A provider can't change another one while it is being built, so the flag waits a microtask.
  void mark(bool offline) => scheduleMicrotask(() => status.set(offline));
  try {
    final json = await fetch().timeout(readTimeout);
    final value = parse(json);
    if (user != null) unawaited(cache.write(user, key, json));
    mark(false);
    return value;
  } on TripGoneException catch (gone) {
    // The saved copy must not stand in for a trip the user may no longer see.
    if (user != null) await cache.removeTrip(user, gone.tripId);
    mark(false);
    rethrow;
  } catch (error, stack) {
    // The saved copy would hide a fault in reading the new one.
    reportError(error, stack, where: key.split('-').first);
    final saved = user == null ? null : await cache.read(user, key);
    if (saved == null) Error.throwWithStackTrace(error, stack);
    mark(true);
    return parse(saved);
  }
}
