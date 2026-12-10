import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../result/result.dart';
import 'load_state.dart';

/// Reads one screen's data with [_load] and keeps it. With [refreshEvery]
/// it reads again on a timer (for example the walk-in waiting card), keeping
/// the old data on screen while it does.
class LoadCubit<T> extends Cubit<LoadState<T>> {
  LoadCubit(this._load, {Duration? refreshEvery})
      : super(LoadState<T>.loading()) {
    if (refreshEvery != null) {
      _timer = Timer.periodic(refreshEvery, (_) => load(isSilent: true));
    }
  }

  final ResultFuture<T> Function() _load;
  Timer? _timer;
  bool _isLoading = false;

  /// [isSilent] keeps the current data on screen instead of a spinner.
  Future<void> load({bool isSilent = false}) async {
    if (_isLoading) return;
    _isLoading = true;
    if (!isSilent || !state.hasValue) {
      emit(LoadState.loading(data: state.data, hasValue: state.hasValue));
    }
    final result = await _load();
    _isLoading = false;
    if (isClosed) return;
    result.match(
      (failure) {
        // A failed background refresh keeps the screen as it is.
        if (isSilent && state.hasValue) return;
        emit(LoadState.failure(failure,
            data: state.data, hasValue: state.hasValue));
      },
      (data) => emit(LoadState.ready(data)),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
