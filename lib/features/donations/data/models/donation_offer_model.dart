import '../../domain/entities/donation_offer.dart';

abstract final class DonationOfferModel {
  static DonationOffer fromJson(Map<String, dynamic> j) => DonationOffer(
        id: j['id'] as String,
        donorId: j['donor_id'] as String,
        donorName: (j['donor_name'] as String?) ?? '',
        candidateId: j['candidate_id'] as String,
        candidateName: (j['candidate_name'] as String?) ?? '',
        sectorCode: (j['sector_code'] as String?) ?? '',
        description: (j['description'] as String?) ?? '',
        quantity: (j['quantity'] as num).toInt(),
        mode: DonationMode.fromDb(j['mode'] as String?),
        status: DonationStatus.fromDb(j['status'] as String?),
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}
