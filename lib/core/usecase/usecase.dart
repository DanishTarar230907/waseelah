import '../result/result.dart';

/// One class per user action. [P] is the parameter object, [T] the success value.
abstract interface class UseCase<T, P> {
  Future<Result<T>> call(P params);
}

/// Use case that exposes a live stream (e.g. realtime feeds, session changes).
abstract interface class StreamUseCase<T, P> {
  Stream<T> call(P params);
}

final class NoParams {
  const NoParams();
}
