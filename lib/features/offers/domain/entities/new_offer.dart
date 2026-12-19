import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';

/// Input of "make an offer".
final class NewOffer extends Equatable {
  const NewOffer({required this.requestId, this.message = '', this.eta, this.listingId});

  static const maxMessage = 500;

  final String requestId;
  final String message;
  final DateTime? eta;
  final String? listingId;

  ValidationFailure? validate({DateTime? now}) {
    if (message.trim().length > maxMessage) return const ValidationFailure('The message is too long (max 500 characters).');
    if (eta != null && !eta!.isAfter(now ?? DateTime.now())) return const ValidationFailure('The delivery time must be in the future.');
    return null;
  }

  @override
  List<Object?> get props => [requestId, message, eta, listingId];
}
