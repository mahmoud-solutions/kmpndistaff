import 'package:equatable/equatable.dart';

import '../errors/failures.dart';

enum LoadStatus { loading, ready, failure }

/// The state of one screen's data read from the backend.
///
/// [hasValue] says whether [data] was read at least once; [data] itself may
/// be null when null is a real answer (for example «no active emergency»).
class LoadState<T> extends Equatable {
  const LoadState.loading({this.data, this.hasValue = false})
      : status = LoadStatus.loading,
        failure = null;

  const LoadState.ready(T this.data)
      : status = LoadStatus.ready,
        hasValue = true,
        failure = null;

  const LoadState.failure(Failure this.failure,
      {this.data, this.hasValue = false})
      : status = LoadStatus.failure;

  final LoadStatus status;

  /// The last data read; kept while reloading so the screen does not blink.
  final T? data;
  final bool hasValue;
  final Failure? failure;

  @override
  List<Object?> get props => [status, data, hasValue, failure];
}
