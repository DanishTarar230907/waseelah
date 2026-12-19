import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../map_location/domain/entities/nearby.dart';
import '../../domain/entities/delivery_request.dart';
import '../../domain/entities/new_request.dart';
import '../../domain/entities/request_enums.dart';
import '../../domain/entities/request_filter.dart';
import '../models/delivery_request_model.dart';
import '../models/nearby_request_model.dart';

abstract interface class RequestRemoteDataSource {
  Future<List<NearbyRequestModel>> nearby(NearbyQuery query);
  Stream<List<DeliveryRequest>> watchFeed(RequestFilter filter);
  Stream<DeliveryRequest?> watchRequest(String id);
  Stream<List<DeliveryEvent>> watchEvents(String requestId);
  Future<String> create(NewRequest request);
  Future<void> advance(String requestId, RequestStatus to, {String? proofPath, String? note});
}

final class SupabaseRequestRemoteDataSource implements RequestRemoteDataSource {
  SupabaseRequestRemoteDataSource(this._client);
  final SupabaseClient _client;

  @override
  Future<List<NearbyRequestModel>> nearby(NearbyQuery q) async {
    final rows = await _client.rpc('nearby_requests', params: {'p_lat': q.center.lat, 'p_lng': q.center.lng, 'p_radius_km': q.radiusKm}) as List;
    return rows.cast<Map<String, dynamic>>().map(NearbyRequestModel.fromJson).toList();
  }

  Future<List<DeliveryRequest>> _fetchFeed(RequestFilter f) async {
    var q = _client.from('requests_feed').select();
    if (f.type != null) q = q.eq('type', f.type!.dbValue);
    if (f.status != null) q = q.eq('status', f.status!.dbValue);
    if (f.urgency != null) q = q.eq('urgency', f.urgency!.dbValue);
    if (f.sectorId != null) q = q.eq('sector_id', f.sectorId!);
    if (f.candidateId != null) q = q.eq('candidate_id', f.candidateId!);
    final rows = await q.order('created_at', ascending: false).limit(100) as List;
    return rows.cast<Map<String, dynamic>>().map((j) => DeliveryRequestModel.fromJson(j)).toList();
  }

  Future<DeliveryRequest?> _fetchOne(String id) async {
    final row = await _client.from('requests_feed').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    final offer = await _client.from('offers').select('provider_id').eq('request_id', id).eq('status', 'accepted').maybeSingle();
    return DeliveryRequestModel.fromJson(row, acceptedProviderId: offer?['provider_id'] as String?);
  }

  Future<List<DeliveryEvent>> _fetchEvents(String requestId) async {
    final rows = await _client.from('delivery_events').select().eq('request_id', requestId).order('created_at', ascending: true) as List;
    return rows.cast<Map<String, dynamic>>().map(DeliveryRequestModel.eventFromJson).toList();
  }

  @override
  Stream<List<DeliveryRequest>> watchFeed(RequestFilter filter) => _live(table: 'requests', fetch: () => _fetchFeed(filter));

  @override
  Stream<DeliveryRequest?> watchRequest(String id) => _live(table: 'requests', filterColumn: 'id', filterValue: id, extraTable: 'offers', fetch: () => _fetchOne(id));

  @override
  Stream<List<DeliveryEvent>> watchEvents(String requestId) => _live(table: 'delivery_events', filterColumn: 'request_id', filterValue: requestId, fetch: () => _fetchEvents(requestId));

  /// Emits [fetch] once, then again after every Realtime change on [table] (views cannot be subscribed to directly).
  Stream<T> _live<T>({required String table, required Future<T> Function() fetch, String? filterColumn, String? filterValue, String? extraTable}) {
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

    RealtimeChannel listen(String t, {bool filtered = true}) {
      final name = 'wsl-$t-${DateTime.now().microsecondsSinceEpoch}';
      return _client
          .channel(name)
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: t,
            filter: filtered && filterColumn != null && filterValue != null ? PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: filterColumn, value: filterValue) : null,
            callback: (_) => refresh(),
          )
          .subscribe();
    }

    controller = StreamController<T>(
      onListen: () {
        refresh();
        channels.add(listen(table));
        if (extraTable != null) channels.add(listen(extraTable, filtered: false));
      },
      onCancel: () async {
        for (final c in channels) {
          await _client.removeChannel(c);
        }
        await controller.close();
      },
    );
    return controller.stream;
  }

  @override
  Future<String> create(NewRequest r) async {
    final row = await _client.rpc('create_request', params: {
      'p_type': r.type.dbValue,
      'p_title': r.title.trim(),
      'p_quantity': r.quantity,
      'p_note': r.note.trim(),
      'p_urgency': r.urgency.dbValue,
      'p_lat': r.point.lat,
      'p_lng': r.point.lng,
      'p_address_hint': r.addressHint.trim(),
      'p_photo_path': r.photoPath,
    });
    return (row as Map<String, dynamic>)['id'] as String;
  }

  @override
  Future<void> advance(String requestId, RequestStatus to, {String? proofPath, String? note}) async {
    await _client.rpc('advance_request', params: {'p_request': requestId, 'p_to': to.dbValue, 'p_proof': proofPath, 'p_note': note});
  }
}
