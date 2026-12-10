import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/planner_backend_entities.dart';
import '../repositories/planner_repository.dart';

/// task_detail and task_technician.
class GetPlannerTaskDetail extends UseCase<PlannerTaskDetailEntity, String> {
  const GetPlannerTaskDetail(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<PlannerTaskDetailEntity> call(String params) =>
      _repository.getTaskDetail(params);
}
