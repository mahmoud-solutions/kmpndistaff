import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/planner_backend_entities.dart';
import '../repositories/planner_repository.dart';

/// planner_home.
class GetPlannerSummary extends UseCase<PlannerSummaryEntity, int> {
  const GetPlannerSummary(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<PlannerSummaryEntity> call(int params) =>
      _repository.getSummary(params);
}
