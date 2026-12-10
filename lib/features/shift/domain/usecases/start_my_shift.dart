import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/shift_session_entity.dart';
import '../repositories/shift_repository.dart';

/// Opens the shift of one schedule row. Fails with `too_early` more than
/// 30 minutes before the start, and with `shift_over` after the end.
class StartMyShift extends UseCase<ShiftSessionEntity, String> {
  const StartMyShift(this._repository);

  final ShiftRepository _repository;

  @override
  ResultFuture<ShiftSessionEntity> call(String scheduleId) =>
      _repository.startMyShift(scheduleId);
}
