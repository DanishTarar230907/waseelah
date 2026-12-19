import 'package:equatable/equatable.dart';

import '../../../map_location/domain/entities/geo_point.dart';
import '../../../profile/domain/entities/provider_type.dart';

/// Surplus food a business or organisation offers (row of `surplus_listings_view`).
final class SurplusListing extends Equatable {
  const SurplusListing({
    required this.id,
    required this.providerId,
    required this.providerName,
    required this.providerType,
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.expiresAt,
    required this.isActive,
    required this.createdAt,
    this.photoPath,
    this.branchAddress = '',
    this.point,
  });

  final String id;
  final String providerId;
  final String providerName;
  final ProviderType providerType;
  final String productName;
  final int quantity;
  final String unit;
  final DateTime expiresAt;
  final bool isActive;
  final DateTime createdAt;
  final String? photoPath;
  final String branchAddress;
  final GeoPoint? point;

  bool isExpired(DateTime now) => !expiresAt.isAfter(now);

  /// Still on the shelf: not taken by an accepted offer and not past its expiry.
  bool isAvailable(DateTime now) => isActive && !isExpired(now);

  @override
  List<Object?> get props => [id, providerId, providerName, providerType, productName, quantity, unit, expiresAt, isActive, createdAt, photoPath, branchAddress, point];
}
