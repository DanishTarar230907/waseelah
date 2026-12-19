import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/photo_storage.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/new_listing.dart';
import '../../domain/entities/surplus_listing.dart';

final availableSurplusProvider = StreamProvider.autoDispose<List<SurplusListing>>((ref) => ref.watch(watchAvailableSurplusProvider)(const NoParams()));

final myListingsProvider = StreamProvider.autoDispose<List<SurplusListing>>((ref) => ref.watch(watchMyListingsProvider)(const NoParams()));

class ListingActions extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Result<void>> publish(NewListing listing, {Uint8List? photo}) async {
    state = const AsyncLoading();
    var toCreate = listing;
    if (photo != null) {
      final uploaded = await ref.read(photoStorageProvider).upload(PhotoBucket.listing, photo);
      switch (uploaded) {
        case Err(:final failure):
          state = AsyncError(failure, StackTrace.current);
          return Err(failure);
        case Success(:final value):
          toCreate = listing.withPhoto(value);
      }
    }
    final result = await ref.read(createListingProvider)(toCreate);
    state = result.when(success: (_) => const AsyncData(null), failure: (f) => AsyncError(f, StackTrace.current));
    return result;
  }

  Future<Result<void>> takeDown(String id) async {
    state = const AsyncLoading();
    final result = await ref.read(deactivateListingProvider)(id);
    state = result.when(success: (_) => const AsyncData(null), failure: (f) => AsyncError(f, StackTrace.current));
    return result;
  }
}

final listingActionsProvider = AsyncNotifierProvider<ListingActions, void>(ListingActions.new);
