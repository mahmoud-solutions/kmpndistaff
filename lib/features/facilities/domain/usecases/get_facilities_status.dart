import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/facility_backend_entities.dart';
import '../repositories/facilities_repository.dart';

/// facilities_today merged with facilities_status.
class GetFacilitiesStatus extends UseCase<List<FacilityStatusEntity>, int> {
  const GetFacilitiesStatus(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<List<FacilityStatusEntity>> call(int params) =>
      _repository.getFacilities(params);
}
