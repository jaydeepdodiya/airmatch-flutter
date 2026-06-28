import 'package:equatable/equatable.dart';

import 'failures.dart';

/// Sealed success/failure result — use instead of throwing across domain layers.
sealed class Result<T> extends Equatable {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailed => this is Failed<T>;

  T? get valueOrNull => switch (this) {
        Success(:final value) => value,
        Failed() => null,
      };

  Failure? get failureOrNull => switch (this) {
        Success() => null,
        Failed(:final failure) => failure,
      };
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;

  @override
  List<Object?> get props => [value];
}

final class Failed<T> extends Result<T> {
  const Failed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
