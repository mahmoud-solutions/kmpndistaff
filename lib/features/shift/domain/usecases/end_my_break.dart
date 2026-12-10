import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/shift_repository.dart';

/// Ends the running break so the staff member is on duty again.
class EndMyBreak extends UseCase<void, String> {
  const EndMyBreak(this._repository);

  final ShiftRepository _repository;

  @override
  ResultVoid call(String breakId) => _repository.endMyBreak(breakId);
}
