import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/planner_backend_entities.dart';
import '../repositories/planner_repository.dart';

class GetPlannerTasksParams extends Equatable {
  const GetPlannerTasksParams({
    required this.compoundId,
    required this.filter,
  });

  final int compoundId;
  final PlannerTasksFilter filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// planner_tasks of one filter, oldest first.
class GetPlannerTasks
    extends UseCase<List<PlannerTaskRowEntity>, GetPlannerTasksParams> {
  const GetPlannerTasks(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<List<PlannerTaskRowEntity>> call(GetPlannerTasksParams params) =>
      _repository.getTasks(
          compoundId: params.compoundId, filter: params.filter);
}
