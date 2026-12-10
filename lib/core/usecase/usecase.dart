import 'package:equatable/equatable.dart';

import '../result/result.dart';

/// One business action, called by a Cubit: `await useCase(params)`.
abstract class UseCase<T, Params> {
  const UseCase();

  ResultFuture<T> call(Params params);
}

/// For use cases that take nothing.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
