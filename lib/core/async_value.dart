import 'package:equatable/equatable.dart';

/// The three states of a value that is fetched asynchronously.
sealed class Async<T> extends Equatable {
  const Async();
}

final class AsyncLoading<T> extends Async<T> {
  const AsyncLoading();

  @override
  List<Object?> get props => const [];
}

final class AsyncData<T> extends Async<T> {
  const AsyncData(this.value);

  final T value;

  @override
  List<Object?> get props => [value];
}

final class AsyncFailure<T> extends Async<T> {
  const AsyncFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
