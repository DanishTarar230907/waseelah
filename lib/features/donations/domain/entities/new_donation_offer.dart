import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import 'donation_offer.dart';

final class NewDonationOffer extends Equatable {
  const NewDonationOffer({required this.candidateId, required this.description, required this.quantity, required this.mode});

  static const maxQuantity = 1000;
  static const maxDescription = 300;

  final String candidateId;
  final String description;
  final int quantity;
  final DonationMode mode;

  ValidationFailure? validate() {
    final d = description.trim();
    if (candidateId.isEmpty) return const ValidationFailure('Please choose a candidate.');
    if (d.length < 3) return const ValidationFailure('Please describe what you would like to donate.');
    if (d.length > maxDescription) return const ValidationFailure('The description is too long (max 300 characters).');
    if (quantity < 1 || quantity > maxQuantity) return const ValidationFailure('Quantity must be between 1 and 1000.');
    return null;
  }

  @override
  List<Object?> get props => [candidateId, description, quantity, mode];
}
