import 'package:equatable/equatable.dart';

import '../../../map_location/domain/entities/geo_point.dart';
import 'request_enums.dart';

/// A row of the public request feed (coarse location only; exact address is private).
final class DeliveryRequest extends Equatable {
  const DeliveryRequest({
    required this.id,
    required this.candidateId,
    required this.candidateName,
    required this.candidateVerified,
    required this.sectorId,
    required this.sectorCode,
    required this.type,
    required this.title,
    required this.quantity,
    required this.note,
    required this.urgency,
    required this.status,
    required this.expiresAt,
    required this.createdAt,
    required this.point,
    this.photoPath,
    this.acceptedProviderId,
  });

  final String id;
  final String candidateId;
  final String candidateName;
  final bool candidateVerified;
  final String sectorId;
  final String sectorCode;
  final RequestType type;
  final String title;
  final int quantity;
  final String note;
  final Urgency urgency;
  final RequestStatus status;
  final DateTime expiresAt;
  final DateTime createdAt;
  final GeoPoint point;
  final String? photoPath;

  /// Set on the detail view when an offer has been accepted.
  final String? acceptedProviderId;

  DeliveryRequest withAcceptedProvider(String? providerId) => DeliveryRequest(
        id: id,
        candidateId: candidateId,
        candidateName: candidateName,
        candidateVerified: candidateVerified,
        sectorId: sectorId,
        sectorCode: sectorCode,
        type: type,
        title: title,
        quantity: quantity,
        note: note,
        urgency: urgency,
        status: status,
        expiresAt: expiresAt,
        createdAt: createdAt,
        point: point,
        photoPath: photoPath,
        acceptedProviderId: providerId,
      );

  @override
  List<Object?> get props => [id, candidateId, candidateName, candidateVerified, sectorId, sectorCode, type, title, quantity, note, urgency, status, expiresAt, createdAt, point, photoPath, acceptedProviderId];
}

/// One step of a request's history (the "timeline").
final class DeliveryEvent extends Equatable {
  const DeliveryEvent({required this.id, required this.fromStatus, required this.toStatus, required this.createdAt, this.actorId, this.proofPath, this.note = ''});

  final String id;
  final RequestStatus? fromStatus;
  final RequestStatus toStatus;
  final String? actorId;
  final String? proofPath;
  final String note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, fromStatus, toStatus, actorId, proofPath, note, createdAt];
}
