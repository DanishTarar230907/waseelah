import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// A table to watch, optionally narrowed to rows where [column] = [value].
final class LiveSource {
  const LiveSource(this.table, {this.column, this.value});
  final String table;
  final String? column;
  final String? value;
}

/// Emits [fetch] once, then again after every Realtime change on any of [sources].
/// Views cannot be subscribed to directly, so pages watch the underlying tables and re-read the view.
Stream<T> liveQuery<T>(SupabaseClient client, {required List<LiveSource> sources, required Future<T> Function() fetch}) {
  late final StreamController<T> controller;
  final channels = <RealtimeChannel>[];

  Future<void> refresh() async {
    try {
      final value = await fetch();
      if (!controller.isClosed) controller.add(value);
    } catch (e, st) {
      if (!controller.isClosed) controller.addError(e, st);
    }
  }

  RealtimeChannel listen(LiveSource s) => client
      .channel('wsl-${s.table}-${DateTime.now().microsecondsSinceEpoch}')
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: s.table,
        filter: s.column != null && s.value != null ? PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: s.column!, value: s.value!) : null,
        callback: (_) => refresh(),
      )
      .subscribe();

  controller = StreamController<T>(
    onListen: () {
      refresh();
      channels.addAll(sources.map(listen));
    },
    onCancel: () async {
      for (final c in channels) {
        await client.removeChannel(c);
      }
      await controller.close();
    },
  );
  return controller.stream;
}
