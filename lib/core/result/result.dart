import 'package:fpdart/fpdart.dart';

import '../errors/error_mapper.dart';
import '../errors/failures.dart';

/// What every repository returns: a [Failure] or the value.
typedef ResultFuture<T> = Future<Either<Failure, T>>;
typedef ResultVoid = ResultFuture<void>;

/// Runs a backend call and turns anything it throws into a [Failure].
ResultFuture<T> runAndCatchFailure<T>(Future<T> Function() body) async {
  try {
    return Right(await body());
  } catch (error, stackTrace) {
    return Left(mapExceptionToFailure(error, stackTrace));
  }
}
