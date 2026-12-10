import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/desk_backend_entities.dart';
import '../repositories/desk_repository.dart';

/// lost_items: found items still stored, with a matching report if any.
class GetStoredFoundItems extends UseCase<List<DeskFoundItemRowEntity>, int> {
  const GetStoredFoundItems(this._repository);

  final DeskRepository _repository;

  @override
  ResultFuture<List<DeskFoundItemRowEntity>> call(int params) =>
      _repository.getStoredItems(params);
}
