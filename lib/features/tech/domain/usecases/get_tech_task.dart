import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/tech_work_order_entity.dart';
import '../repositories/tech_repository.dart';

/// One order: its my_tasks row completed with task_detail.
class GetTechTask extends UseCase<TechWorkOrderEntity, String> {
  const GetTechTask(this._repository);

  final TechRepository _repository;

  @override
  ResultFuture<TechWorkOrderEntity> call(String params) =>
      _repository.getTask(params);
}
