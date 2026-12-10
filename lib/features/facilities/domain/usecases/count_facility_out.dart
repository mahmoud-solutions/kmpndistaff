import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/facilities_repository.dart';

/// occupancy_out: returns the new count.
class CountFacilityOut extends UseCase<int, int> {
  const CountFacilityOut(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<int> call(int params) => _repository.countOut(params);
}
