import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/planner_backend_entities.dart';
import '../repositories/planner_repository.dart';

class GetPlannerDueTasks extends UseCase<List<PlannerDueRowEntity>, int> {
  const GetPlannerDueTasks(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<List<PlannerDueRowEntity>> call(int params) =>
      _repository.getDueTasks(params);
}
