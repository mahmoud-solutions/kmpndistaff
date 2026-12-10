import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/running_break_entity.dart';
import '../repositories/shift_repository.dart';

/// The break this phone started in the session with the given id, if it
/// was not ended yet.
class GetMyRunningBreak extends UseCase<RunningBreakEntity?, String> {
  const GetMyRunningBreak(this._repository);

  final ShiftRepository _repository;

  @override
  ResultFuture<RunningBreakEntity?> call(String sessionId) =>
      _repository.getMyRunningBreak(sessionId);
}
