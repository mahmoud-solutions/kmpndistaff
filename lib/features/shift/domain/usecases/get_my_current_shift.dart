import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/my_shift_entity.dart';
import '../repositories/shift_repository.dart';

/// Today's shift of the signed-in staff member in [int] compound, with the
/// previous person's handover note. Null when nothing is scheduled.
class GetMyCurrentShift extends UseCase<MyShiftEntity?, int> {
  const GetMyCurrentShift(this._repository);

  final ShiftRepository _repository;

  @override
  ResultFuture<MyShiftEntity?> call(int compoundId) =>
      _repository.getMyCurrentShift(compoundId);
}
