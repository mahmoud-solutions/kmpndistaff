import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/planner_repository.dart';

/// The order's version from task_detail, sent back with every decision.
class GetOrderVersion extends UseCase<int, String> {
  const GetOrderVersion(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<int> call(String params) => _repository.getOrderVersion(params);
}
