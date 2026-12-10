import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/facilities_repository.dart';

/// occupancy_in: returns the new count.
class CountFacilityIn extends UseCase<int, int> {
  const CountFacilityIn(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<int> call(int params) => _repository.countIn(params);
}
