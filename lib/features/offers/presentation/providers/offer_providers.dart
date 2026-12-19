import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/new_offer.dart';
import '../../domain/entities/offer.dart';

final requestOffersProvider = StreamProvider.autoDispose.family<List<Offer>, String>((ref, requestId) => ref.watch(watchRequestOffersProvider)(requestId));

final myOffersProvider = StreamProvider.autoDispose<List<Offer>>((ref) => ref.watch(watchMyOffersProvider)(const NoParams()));

/// Make / accept / withdraw. One controller so every button shares the busy state.
class OfferActions extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Result<void>> _run(Future<Result<void>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    state = result.when(success: (_) => const AsyncData(null), failure: (f) => AsyncError(f, StackTrace.current));
    return result;
  }

  Future<Result<void>> make(NewOffer offer) => _run(() => ref.read(makeOfferProvider)(offer));
  Future<Result<void>> accept(String id) => _run(() => ref.read(acceptOfferProvider)(id));
  Future<Result<void>> withdraw(String id) => _run(() => ref.read(withdrawOfferProvider)(id));
}

final offerActionsProvider = AsyncNotifierProvider<OfferActions, void>(OfferActions.new);
