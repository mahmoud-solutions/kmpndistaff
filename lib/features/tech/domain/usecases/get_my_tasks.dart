import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/tech_work_order_entity.dart';
import '../repositories/tech_repository.dart';

/// my_tasks of a day (null = today), the current one first.
class GetMyTasks extends UseCase<List<TechWorkOrderEntity>, DateTime?> {
  const GetMyTasks(this._repository);

  final TechRepository _repository;

  @override
  ResultFuture<List<TechWorkOrderEntity>> call(DateTime? params) =>
      _repository.getMyTasks(params);
}
