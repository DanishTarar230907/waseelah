import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/photo_storage.dart';
import '../../domain/entities/delivery_request.dart';
import '../../domain/entities/new_request.dart';
import '../../domain/entities/request_enums.dart';
import '../../domain/entities/request_filter.dart';
import '../../domain/usecases/request_usecases.dart';

/// Filters chosen on the feed page.
class RequestFilterController extends Notifier<RequestFilter> {
  @override
  RequestFilter build() => const RequestFilter();
  void set(RequestFilter f) => state = f;
  void clear() => state = RequestFilter(candidateId: state.candidateId);
}

final requestFilterProvider = NotifierProvider.autoDispose<RequestFilterController, RequestFilter>(RequestFilterController.new);

final requestFeedProvider = StreamProvider.autoDispose<List<DeliveryRequest>>((ref) => ref.watch(watchRequestFeedProvider)(ref.watch(requestFilterProvider)));

final requestDetailProvider = StreamProvider.autoDispose.family<DeliveryRequest?, String>((ref, id) => ref.watch(watchRequestProvider)(id));

final requestEventsProvider = StreamProvider.autoDispose.family<List<DeliveryEvent>, String>((ref, id) => ref.watch(watchRequestEventsProvider)(id));

/// Uploads an optional photo, then creates the request.
class CreateRequestController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Result<String>> submit(NewRequest request, {Uint8List? photo}) async {
    state = const AsyncLoading();
    var toCreate = request;
    if (photo != null) {
      final uploaded = await ref.read(photoStorageProvider).upload(PhotoBucket.request, photo);
      switch (uploaded) {
        case Err(:final failure):
          state = AsyncError(failure, StackTrace.current);
          return Err(failure);
        case Success(:final value):
          toCreate = NewRequest(type: request.type, title: request.title, quantity: request.quantity, urgency: request.urgency, point: request.point, note: request.note, addressHint: request.addressHint, photoPath: value);
      }
    }
    final result = await ref.read(createRequestProvider)(toCreate);
    state = result.when(success: (_) => const AsyncData(null), failure: (f) => AsyncError(f, StackTrace.current));
    return result;
  }
}

final createRequestControllerProvider = AsyncNotifierProvider<CreateRequestController, void>(CreateRequestController.new);

/// Runs a lifecycle move (optionally uploading a proof photo first).
class AdvanceRequestController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Result<void>> advance(DeliveryRequest request, RequestStatus to, {Uint8List? proofBytes}) async {
    state = const AsyncLoading();
    String? proofPath;
    if (proofBytes != null) {
      final uploaded = await ref.read(photoStorageProvider).upload(PhotoBucket.proof, proofBytes);
      switch (uploaded) {
        case Err(:final failure):
          state = AsyncError(failure, StackTrace.current);
          return Err(failure);
        case Success(:final value):
          proofPath = value;
      }
    }
    final result = await ref.read(advanceRequestProvider)(AdvanceParams(request: request, to: to, proofPath: proofPath));
    state = result.when(success: (_) => const AsyncData(null), failure: (f) => AsyncError(f, StackTrace.current));
    return result;
  }
}

final advanceRequestControllerProvider = AsyncNotifierProvider<AdvanceRequestController, void>(AdvanceRequestController.new);
