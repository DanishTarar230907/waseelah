import 'package:equatable/equatable.dart';

enum DonationMode {
  pickup,
  dropoff;

  static DonationMode fromDb(String? v) => DonationMode.values.firstWhere((m) => m.name == v, orElse: () => DonationMode.pickup);
}

enum DonationStatus {
  pending,
  accepted,
  declined,
  completed,
  cancelled;

  static DonationStatus fromDb(String? v) => DonationStatus.values.firstWhere((s) => s.name == v, orElse: () => DonationStatus.pending);
}

/// A donor's direct offer of goods to a candidate (row of `donation_offers_view`).
final class DonationOffer extends Equatable {
  const DonationOffer({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.candidateId,
    required this.candidateName,
    required this.sectorCode,
    required this.description,
    required this.quantity,
    required this.mode,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String donorId;
  final String donorName;
  final String candidateId;
  final String candidateName;
  final String sectorCode;
  final String description;
  final int quantity;
  final DonationMode mode;
  final DonationStatus status;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, donorId, donorName, candidateId, candidateName, sectorCode, description, quantity, mode, status, createdAt];
}
