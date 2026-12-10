import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/desk_repository.dart';

/// parcel_call_attempt: the resident was called.
class LogParcelCallAttempt extends UseCase<void, String> {
  const LogParcelCallAttempt(this._repository);

  final DeskRepository _repository;

  @override
  ResultVoid call(String params) => _repository.logCallAttempt(params);
}
