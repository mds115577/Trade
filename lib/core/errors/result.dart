import 'app_failure.dart';

/// Explicit success/failure outcome for commands with expected failures.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;

  /// The failure, or null on success.
  AppFailure? get failureOrNull => switch (this) {
    Success<T>() => null,
    Failure<T>(:final failure) => failure,
  };

  /// The value, or null on failure.
  T? get valueOrNull => switch (this) {
    Success<T>(:final value) => value,
    Failure<T>() => null,
  };
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.failure);
  final AppFailure failure;
}
