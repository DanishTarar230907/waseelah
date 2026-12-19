import '../../../map_location/domain/entities/geo_point.dart';
import '../../domain/entities/delivery_request.dart';
import '../../domain/entities/request_enums.dart';

/// Maps rows of the `requests_feed` view and `delivery_events` table to domain entities.
abstract final class DeliveryRequestModel {
  static DeliveryRequest fromJson(Map<String, dynamic> j, {String? acceptedProviderId}) => DeliveryRequest(
        id: j['id'] as String,
        candidateId: j['candidate_id'] as String,
        candidateName: (j['candidate_name'] as String?) ?? '',
        candidateVerified: (j['candidate_verified'] as bool?) ?? false,
        sectorId: j['sector_id'] as String,
        sectorCode: (j['sector_code'] as String?) ?? '',
        type: RequestType.fromDb(j['type'] as String?),
        title: j['title'] as String,
        quantity: (j['quantity'] as num).toInt(),
        note: (j['note'] as String?) ?? '',
        urgency: Urgency.fromDb(j['urgency'] as String?),
        status: RequestStatus.fromDb(j['status'] as String?),
        expiresAt: DateTime.parse(j['expires_at'] as String),
        createdAt: DateTime.parse(j['created_at'] as String),
        point: GeoPoint((j['lat'] as num).toDouble(), (j['lng'] as num).toDouble()),
        photoPath: j['photo_path'] as String?,
        acceptedProviderId: acceptedProviderId,
      );

  static DeliveryEvent eventFromJson(Map<String, dynamic> j) => DeliveryEvent(
        id: j['id'] as String,
        fromStatus: j['from_status'] == null ? null : RequestStatus.fromDb(j['from_status'] as String),
        toStatus: RequestStatus.fromDb(j['to_status'] as String?),
        actorId: j['actor_id'] as String?,
        proofPath: j['proof_path'] as String?,
        note: (j['note'] as String?) ?? '',
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}
