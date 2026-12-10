import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

/// lift_unit_suspension.
class LiftUnitSuspension extends UseCase<void, String> {
  const LiftUnitSuspension(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(String params) => _repository.liftUnitSuspension(params);
}
