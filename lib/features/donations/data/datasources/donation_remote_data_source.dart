import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/live_query.dart';
import '../../domain/entities/donation_offer.dart';
import '../../domain/entities/new_donation_offer.dart';
import '../models/donation_offer_model.dart';

abstract interface class DonationRemoteDataSource {
  Stream<List<DonationOffer>> watchMine();
  Future<void> create(NewDonationOffer offer);
  Future<void> respond(String offerId, DonationStatus to);
}

final class SupabaseDonationRemoteDataSource implements DonationRemoteDataSource {
  SupabaseDonationRemoteDataSource(this._client);
  final SupabaseClient _client;

  @override
  Stream<List<DonationOffer>> watchMine() {
    final uid = _client.auth.currentUser?.id ?? '';
    return liveQuery(
      _client,
      sources: const [LiveSource('donation_offers')],
      fetch: () async {
        final rows = await _client.from('donation_offers_view').select().or('donor_id.eq.$uid,candidate_id.eq.$uid').order('created_at', ascending: false).limit(100) as List;
        return rows.cast<Map<String, dynamic>>().map(DonationOfferModel.fromJson).toList();
      },
    );
  }

  @override
  Future<void> create(NewDonationOffer o) async {
    await _client.rpc('create_donation_offer', params: {'p_candidate': o.candidateId, 'p_description': o.description.trim(), 'p_quantity': o.quantity, 'p_mode': o.mode.name});
  }

  @override
  Future<void> respond(String offerId, DonationStatus to) async {
    await _client.rpc('respond_donation_offer', params: {'p_id': offerId, 'p_to': to.name});
  }
}
