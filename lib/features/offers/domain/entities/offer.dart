import 'package:equatable/equatable.dart';

import '../../../profile/domain/entities/provider_type.dart';

enum OfferStatus {
  pending,
  accepted,
  rejected,
  withdrawn;

  static OfferStatus fromDb(String? v) => OfferStatus.values.firstWhere((s) => s.name == v, orElse: () => OfferStatus.pending);
}

/// A provider's offer to fulfil a request (row of `offers_view`).
final class Offer extends Equatable {
  const Offer({
    required this.id,
    required this.requestId,
    required this.requestTitle,
    required this.providerId,
    required this.providerName,
    required this.providerType,
    required this.message,
    required this.status,
    required this.createdAt,
    this.eta,
    this.listingId,
  });

  final String id;
  final String requestId;
  final String requestTitle;
  final String providerId;
  final String providerName;
  final ProviderType providerType;
  final String message;
  final OfferStatus status;
  final DateTime createdAt;
  final DateTime? eta;
  final String? listingId;

  bool get isPending => status == OfferStatus.pending;

  @override
  List<Object?> get props => [id, requestId, requestTitle, providerId, providerName, providerType, message, status, createdAt, eta, listingId];
}
