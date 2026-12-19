import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/live_query.dart';
import '../../domain/entities/new_listing.dart';
import '../../domain/entities/surplus_listing.dart';
import '../models/surplus_listing_model.dart';

abstract interface class SurplusRemoteDataSource {
  Stream<List<SurplusListing>> watchAvailable();
  Stream<List<SurplusListing>> watchMine();
  Future<void> create(NewListing listing);
  Future<void> deactivate(String listingId);
}

final class SupabaseSurplusRemoteDataSource implements SurplusRemoteDataSource {
  SupabaseSurplusRemoteDataSource(this._client);
  final SupabaseClient _client;

  List<SurplusListing> _map(dynamic rows) => (rows as List).cast<Map<String, dynamic>>().map(SurplusListingModel.fromJson).toList();

  @override
  Stream<List<SurplusListing>> watchAvailable() => liveQuery(
        _client,
        sources: const [LiveSource('surplus_listings')],
        fetch: () async => _map(await _client
            .from('surplus_listings_view')
            .select()
            .eq('is_active', true)
            .gt('expires_at', DateTime.now().toUtc().toIso8601String())
            .order('expires_at', ascending: true)
            .limit(100)),
      );

  @override
  Stream<List<SurplusListing>> watchMine() {
    final uid = _client.auth.currentUser?.id;
    return liveQuery(
      _client,
      sources: [if (uid != null) LiveSource('surplus_listings', column: 'provider_id', value: uid)],
      fetch: () async => _map(await _client.from('surplus_listings_view').select().eq('provider_id', uid ?? '').order('created_at', ascending: false).limit(100)),
    );
  }

  @override
  Future<void> create(NewListing l) async {
    await _client.rpc('create_surplus_listing', params: {
      'p_product': l.productName.trim(),
      'p_quantity': l.quantity,
      'p_unit': l.unit.trim(),
      'p_expires_at': l.expiresAt.toUtc().toIso8601String(),
      'p_photo_path': l.photoPath,
      'p_branch_address': l.branchAddress.trim(),
      'p_food_safe': l.foodSafeConfirmed,
    });
  }

  @override
  Future<void> deactivate(String listingId) async {
    await _client.from('surplus_listings').update({'is_active': false}).eq('id', listingId);
  }
}
