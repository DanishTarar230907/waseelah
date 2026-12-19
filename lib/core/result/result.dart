import '../errors/failures.dart';

/// Either-style result: every use case returns this instead of throwing.
sealed class Result<T> {
  const Result();

  R when<R>({required R Function(T value) success, required R Function(Failure failure) failure}) => switch (this) {
        Success<T>(:final value) => success(value),
        Err<T>(failure: final f) => failure(f),
      };

  bool get isSuccess => this is Success<T>;
  T? get valueOrNull => switch (this) {
        Success<T>(:final value) => value,
        Err<T>() => null,
      };
  Failure? get failureOrNull => switch (this) {
        Success<T>() => null,
        Err<T>(failure: final f) => f,
      };

  Result<R> map<R>(R Function(T value) transform) => switch (this) {
        Success<T>(:final value) => Success(transform(value)),
        Err<T>(failure: final f) => Err(f),
      };
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
