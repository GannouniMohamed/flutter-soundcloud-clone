import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/audius_api.dart';
import 'async_value.dart';

/// Loads one value from the API and lets the screen retry on failure.
class FetchCubit<T> extends Cubit<Async<T>> {
  FetchCubit(this._fetch) : super(const AsyncLoading()) {
    load();
  }

  final Future<T> Function() _fetch;

  Future<void> load() async {
    emit(const AsyncLoading());
    try {
      final value = await _fetch();
      if (!isClosed) emit(AsyncData(value));
    } on ApiException catch (error) {
      if (!isClosed) emit(AsyncFailure(error.message));
    }
  }
}
