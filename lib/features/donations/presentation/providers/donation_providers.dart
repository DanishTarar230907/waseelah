import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/donation_offer.dart';
import '../../domain/entities/new_donation_offer.dart';
import '../../domain/usecases/donation_usecases.dart';

final myDonationsProvider = StreamProvider.autoDispose<List<DonationOffer>>((ref) => ref.watch(watchMyDonationsProvider)(const NoParams()));

class DonationActions extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Result<void>> _run(Future<Result<void>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    state = result.when(success: (_) => const AsyncData(null), failure: (f) => AsyncError(f, StackTrace.current));
    return result;
  }

  Future<Result<void>> create(NewDonationOffer offer) => _run(() => ref.read(createDonationOfferProvider)(offer));
  Future<Result<void>> respond(DonationOffer offer, DonationStatus to) => _run(() => ref.read(respondDonationOfferProvider)(RespondParams(offer: offer, to: to)));
}

final donationActionsProvider = AsyncNotifierProvider<DonationActions, void>(DonationActions.new);
