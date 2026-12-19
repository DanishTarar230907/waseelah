import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../map_location/domain/entities/geo_point.dart';
import 'request_enums.dart';

/// Input of "create a request". [validate] holds the business rules so they are tested without any UI.
final class NewRequest extends Equatable {
  const NewRequest({required this.type, required this.title, required this.quantity, required this.urgency, required this.point, this.note = '', this.addressHint = '', this.photoPath});

  static const maxTitle = 80;
  static const maxQuantity = 1000;
  static const maxNote = 500;

  final RequestType type;
  final String title;
  final int quantity;
  final Urgency urgency;
  final GeoPoint point;
  final String note;
  final String addressHint;
  final String? photoPath;

  ValidationFailure? validate() {
    final t = title.trim();
    if (t.length < 3) return const ValidationFailure('Please enter a short title (at least 3 characters).');
    if (t.length > maxTitle) return const ValidationFailure('The title is too long (max 80 characters).');
    if (quantity < 1 || quantity > maxQuantity) return const ValidationFailure('Quantity must be between 1 and 1000.');
    if (note.length > maxNote) return const ValidationFailure('The note is too long (max 500 characters).');
    if (!point.isValid) return const ValidationFailure('Please set a valid delivery point on the map.');
    return null;
  }

  @override
  List<Object?> get props => [type, title, quantity, urgency, point, note, addressHint, photoPath];
}
