import '../../../map_location/domain/entities/geo_point.dart';
import '../../../profile/domain/entities/provider_type.dart';
import '../../domain/entities/surplus_listing.dart';

abstract final class SurplusListingModel {
  static SurplusListing fromJson(Map<String, dynamic> j) => SurplusListing(
        id: j['id'] as String,
        providerId: j['provider_id'] as String,
        providerName: (j['org_name'] as String?) ?? '',
        providerType: ProviderType.fromDb(j['provider_type'] as String?),
        productName: j['product_name'] as String,
        quantity: (j['quantity'] as num).toInt(),
        unit: (j['unit'] as String?) ?? 'items',
        expiresAt: DateTime.parse(j['expires_at'] as String),
        isActive: (j['is_active'] as bool?) ?? false,
        createdAt: DateTime.parse(j['created_at'] as String),
        photoPath: j['photo_path'] as String?,
        branchAddress: (j['branch_address'] as String?) ?? '',
        point: j['lat'] == null || j['lng'] == null ? null : GeoPoint((j['lat'] as num).toDouble(), (j['lng'] as num).toDouble()),
      );
}
