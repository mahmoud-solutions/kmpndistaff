import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/residents_backend_entities.dart';
import '../repositories/residents_repository.dart';

/// household(p_unit_id).
class GetUnitHousehold extends UseCase<List<UnitHouseholdRowEntity>, int> {
  const GetUnitHousehold(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<UnitHouseholdRowEntity>> call(int params) =>
      _repository.getUnitHousehold(params);
}
