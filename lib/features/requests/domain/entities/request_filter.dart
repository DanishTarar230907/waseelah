import 'package:equatable/equatable.dart';

import 'request_enums.dart';

/// Server-side filters of the request feed. `null` means "any".
final class RequestFilter extends Equatable {
  const RequestFilter({this.type, this.status, this.urgency, this.sectorId, this.candidateId});

  final RequestType? type;
  final RequestStatus? status;
  final Urgency? urgency;
  final String? sectorId;

  /// Set to show only one candidate's requests ("My requests").
  final String? candidateId;

  bool get isEmpty => type == null && status == null && urgency == null && sectorId == null;

  RequestFilter copyWith({
    RequestType? type,
    RequestStatus? status,
    Urgency? urgency,
    String? sectorId,
    String? candidateId,
    bool clearType = false,
    bool clearStatus = false,
    bool clearUrgency = false,
    bool clearSector = false,
  }) =>
      RequestFilter(
        type: clearType ? null : type ?? this.type,
        status: clearStatus ? null : status ?? this.status,
        urgency: clearUrgency ? null : urgency ?? this.urgency,
        sectorId: clearSector ? null : sectorId ?? this.sectorId,
        candidateId: candidateId ?? this.candidateId,
      );

  @override
  List<Object?> get props => [type, status, urgency, sectorId, candidateId];
}
