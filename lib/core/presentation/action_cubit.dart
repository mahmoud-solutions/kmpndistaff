import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../errors/failures.dart';
import '../result/result.dart';

/// Whether a screen is sending something to the backend (true = busy), so
/// its button shows a spinner and a second tap is ignored.
class ActionCubit extends Cubit<bool> {
  ActionCubit() : super(false);

  /// Null when an action is already running.
  Future<Either<Failure, T>?> run<T>(ResultFuture<T> Function() action) async {
    if (state) return null;
    emit(true);
    final result = await action();
    if (!isClosed) emit(false);
    return result;
  }
}
