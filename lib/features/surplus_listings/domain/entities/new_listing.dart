import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';

/// Input of "publish surplus". Business rules live here so they are tested without any UI.
final class NewListing extends Equatable {
  const NewListing({required this.productName, required this.quantity, required this.expiresAt, required this.foodSafeConfirmed, this.unit = 'items', this.branchAddress = '', this.photoPath});

  static const maxQuantity = 10000;
  static const maxHorizon = Duration(days: 7);

  final String productName;
  final int quantity;
  final String unit;
  final DateTime expiresAt;
  final bool foodSafeConfirmed;
  final String branchAddress;
  final String? photoPath;

  ValidationFailure? validate({DateTime? now}) {
    final t = now ?? DateTime.now();
    if (productName.trim().length < 2) return const ValidationFailure('Please enter the product name.');
    if (quantity < 1 || quantity > maxQuantity) return const ValidationFailure('Quantity must be between 1 and 10000.');
    if (!expiresAt.isAfter(t)) return const ValidationFailure('The expiry time must be in the future.');
    if (expiresAt.isAfter(t.add(maxHorizon))) return const ValidationFailure('Surplus can be listed for at most 7 days.');
    if (!foodSafeConfirmed) return const ValidationFailure('Please confirm the food is safe to eat.');
    return null;
  }

  NewListing withPhoto(String path) => NewListing(productName: productName, quantity: quantity, expiresAt: expiresAt, foodSafeConfirmed: foodSafeConfirmed, unit: unit, branchAddress: branchAddress, photoPath: path);

  @override
  List<Object?> get props => [productName, quantity, unit, expiresAt, foodSafeConfirmed, branchAddress, photoPath];
}
