import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'checklist.dart';
import 'documents.dart';
import 'expenses.dart';
import 'offline_cache.dart';
import 'outbox.dart';
import 'place_sources.dart';
import 'providers.dart';
import 'stays.dart';

/// Live updates for one trip, while its screens are open: when a partner changes the schedule,
/// pool, stays, expenses, documents, imports, checklist or travelers, Supabase Realtime tells the app and the screens
/// read again. Missed changes (the phone slept or lost signal) are caught by reading everything
/// again when the channel reconnects and when the app comes back to the front.
final tripLiveProvider = Provider.autoDispose.family<void, String>((ref, tripId) {
  final db = ref.watch(supabaseProvider);

  final refreshers = <String, void Function()>{
    'places': () => ref.invalidate(tripDataProvider(tripId)),
    'itinerary_items': () => ref.invalidate(tripDataProvider(tripId)),
    'stays': () => ref
      ..invalidate(staysProvider(tripId))
      ..invalidate(checklistProvider(tripId)),
    'expenses': () => ref.invalidate(expensesProvider(tripId)),
    // Handing the trip over also touches these rows, and being removed shows in the trip itself.
    'trip_members': () => ref
      ..invalidate(membersProvider(tripId))
      ..invalidate(tripInvitesProvider(tripId))
      ..invalidate(tripDataProvider(tripId)),
    'documents': () => ref.invalidate(documentsProvider(tripId)),
    'video_imports': () => ref.invalidate(importsProvider(tripId)),
    'video_place_candidates': () => ref.invalidate(tripSourcesProvider(tripId)),
    'checklist_items': () => ref.invalidate(checklistProvider(tripId)),
    'checklist_checks': () => ref.invalidate(checklistProvider(tripId)),
  };

  // Several rows often change together (a reorder moves every stop), so wait for a short lull.
  final timers = <String, Timer>{};
  void soon(String table) {
    timers[table]?.cancel();
    timers[table] = Timer(const Duration(milliseconds: 400), () => refreshers[table]!());
  }

  void everything() => refreshers.keys.forEach(soon);

  /// Delete events can't be filtered by trip and carry only the row's id, so a delete counts only
  /// when the row is one this trip's screens show.
  bool shown(String table, String id) => switch (table) {
    'places' => ref.read(tripDataProvider(tripId)).value?.places.any((p) => p.id == id) ?? false,
    'itinerary_items' => ref.read(tripDataProvider(tripId)).value?.items.any((i) => i.id == id) ?? false,
    'stays' => ref.read(staysProvider(tripId)).value?.any((s) => s.id == id) ?? false,
    'expenses' => ref.read(expensesProvider(tripId)).value?.any((e) => e.id == id) ?? false,
    'documents' => ref.read(documentsProvider(tripId)).value?.any((d) => d.id == id) ?? false,
    'checklist_items' => ref.read(checklistProvider(tripId)).value?.items.any((i) => i.id == id) ?? false,
    _ => true,
  };

  var channel = db.channel('trip-app:$tripId');
  for (final table in refreshers.keys) {
    channel = channel
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: table,
          filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'trip_id', value: tripId),
          callback: (_) => soon(table),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: table,
          filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'trip_id', value: tripId),
          callback: (_) => soon(table),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: table,
          callback: (p) {
            // Memberships are marked, not deleted; a delete comes only with its trip or account.
            if (table == 'trip_members') return;
            // A tick has no id of its own: it is known by its item.
            final id = p.oldRecord[table == 'checklist_checks' ? 'item_id' : 'id'];
            if (table == 'checklist_checks') {
              if (id is String && (ref.read(checklistProvider(tripId)).value?.items.any((i) => i.id == id) ?? false)) soon(table);
              return;
            }
            if (id is String && shown(table, id)) soon(table);
          },
        );
  }
  var joined = false;
  channel.subscribe((status, _) {
    if (status != RealtimeSubscribeStatus.subscribed) return;
    // The first join comes with fresh reads anyway; a rejoin may have missed changes.
    if (joined) everything();
    joined = true;
  });

  final lifecycle = AppLifecycleListener(onResume: everything);

  ref.onDispose(() {
    lifecycle.dispose();
    for (final t in timers.values) {
      t.cancel();
    }
    db.removeChannel(channel);
  });
});

/// Saves expenses added without signal: every half minute while any wait, when the app comes back
/// to the front, and as soon as a read works again after failing. Kept alive by the app's root.
final outboxSyncProvider = Provider<void>((ref) {
  final db = ref.watch(supabaseProvider);
  final outbox = ref.watch(outboxStoreProvider);
  final rates = ref.watch(ratesProvider);
  var running = false;

  Future<void> flush() async {
    if (running || db.auth.currentSession == null) return;
    running = true;
    try {
      final saved = await outbox.flush(db, rates);
      for (final tripId in saved) {
        ref.invalidate(expensesProvider(tripId));
      }
    } finally {
      running = false;
    }
  }

  final timer = Timer.periodic(const Duration(seconds: 30), (_) async {
    if ((await outbox.all()).isNotEmpty) await flush();
  });
  final lifecycle = AppLifecycleListener(onResume: flush);
  ref.listen(offlineProvider, (was, now) {
    if (was == true && !now) flush();
  });
  unawaited(flush());

  ref.onDispose(() {
    timer.cancel();
    lifecycle.dispose();
  });
});
