import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/facility_backend_entities.dart';
import '../repositories/facilities_repository.dart';

/// check_in_booking at the door.
class CheckInFacilityBooking extends UseCase<FacilityCheckInEntity, String> {
  const CheckInFacilityBooking(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<FacilityCheckInEntity> call(String params) =>
      _repository.checkIn(params);
}
