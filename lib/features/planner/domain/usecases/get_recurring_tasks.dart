import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/planner_backend_entities.dart';
import '../repositories/planner_repository.dart';

/// recurring_tasks_list.
class GetRecurringTasks extends UseCase<List<PlannerRecurringTaskEntity>, int> {
  const GetRecurringTasks(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<List<PlannerRecurringTaskEntity>> call(int params) =>
      _repository.getRecurringTasks(params);
}
