import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/desk_backend_entities.dart';
import '../repositories/desk_repository.dart';

/// desk_home: parcel counts.
class GetDeskHome extends UseCase<DeskHomeSummaryEntity, int> {
  const GetDeskHome(this._repository);

  final DeskRepository _repository;

  @override
  ResultFuture<DeskHomeSummaryEntity> call(int params) =>
      _repository.getHome(params);
}
