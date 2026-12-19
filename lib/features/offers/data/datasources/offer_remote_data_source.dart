import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/live_query.dart';
import '../../domain/entities/new_offer.dart';
import '../../domain/entities/offer.dart';
import '../models/offer_model.dart';

abstract interface class OfferRemoteDataSource {
  Stream<List<Offer>> watchForRequest(String requestId);
  Stream<List<Offer>> watchMine();
  Future<void> make(NewOffer offer);
  Future<void> accept(String offerId);
  Future<void> withdraw(String offerId);
}

final class SupabaseOfferRemoteDataSource implements OfferRemoteDataSource {
  SupabaseOfferRemoteDataSource(this._client);
  final SupabaseClient _client;

  List<Offer> _map(dynamic rows) => (rows as List).cast<Map<String, dynamic>>().map(OfferModel.fromJson).toList();

  @override
  Stream<List<Offer>> watchForRequest(String requestId) => liveQuery(
        _client,
        sources: [LiveSource('offers', column: 'request_id', value: requestId)],
        fetch: () async => _map(await _client.from('offers_view').select().eq('request_id', requestId).order('created_at', ascending: true)),
      );

  @override
  Stream<List<Offer>> watchMine() {
    final uid = _client.auth.currentUser?.id;
    return liveQuery(
      _client,
      sources: [if (uid != null) LiveSource('offers', column: 'provider_id', value: uid), const LiveSource('requests')],
      fetch: () async => _map(await _client.from('offers_view').select().eq('provider_id', uid ?? '').order('created_at', ascending: false)),
    );
  }

  @override
  Future<void> make(NewOffer o) async {
    await _client.rpc('make_offer', params: {'p_request': o.requestId, 'p_message': o.message.trim(), 'p_eta': o.eta?.toUtc().toIso8601String(), 'p_listing': o.listingId});
  }

  @override
  Future<void> accept(String offerId) async {
    await _client.rpc('accept_offer', params: {'p_offer': offerId});
  }

  @override
  Future<void> withdraw(String offerId) async {
    await _client.rpc('withdraw_offer', params: {'p_offer': offerId});
  }
}
