import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

/// lift_restriction.
class LiftServiceRestriction extends UseCase<void, String> {
  const LiftServiceRestriction(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(String params) => _repository.liftRestriction(params);
}
