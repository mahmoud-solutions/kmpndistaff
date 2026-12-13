import 'package:fpdart/fpdart.dart';

import '../errors/failures.dart';
import '../result/result.dart';

ResultFuture<List<T>> loadAll<T>(Iterable<ResultFuture<T>> loads) async {
  final results = await Future.wait(loads);
  final values = <T>[];
  for (final result in results) {
    switch (result) {
      case Left(value: final Failure failure):
        return Left(failure);
      case Right(value: final T value):
        values.add(value);
    }
  }
  return Right(values);
}
