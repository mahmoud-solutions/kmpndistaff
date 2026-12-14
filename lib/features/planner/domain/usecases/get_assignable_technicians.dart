import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/planner_backend_entities.dart';
import '../repositories/planner_repository.dart';

class GetAssignableTechnicians
    extends UseCase<List<PlannerAssignableTechnicianEntity>, int> {
  const GetAssignableTechnicians(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<List<PlannerAssignableTechnicianEntity>> call(int params) =>
      _repository.getAssignableTechnicians(params);
}
