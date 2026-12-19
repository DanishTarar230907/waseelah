import '../../../profile/domain/entities/provider_type.dart';
import '../../domain/entities/offer.dart';

abstract final class OfferModel {
  static Offer fromJson(Map<String, dynamic> j) => Offer(
        id: j['id'] as String,
        requestId: j['request_id'] as String,
        requestTitle: (j['request_title'] as String?) ?? '',
        providerId: j['provider_id'] as String,
        providerName: (j['org_name'] as String?) ?? '',
        providerType: ProviderType.fromDb(j['provider_type'] as String?),
        message: (j['message'] as String?) ?? '',
        status: OfferStatus.fromDb(j['status'] as String?),
        createdAt: DateTime.parse(j['created_at'] as String),
        eta: j['eta'] == null ? null : DateTime.parse(j['eta'] as String),
        listingId: j['listing_id'] as String?,
      );
}
