import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/facility_backend_entities.dart';
import '../repositories/facilities_repository.dart';

class GetFacilityBookingsParams extends Equatable {
  const GetFacilityBookingsParams({
    required this.compoundId,
    required this.filter,
  });

  final int compoundId;
  final FacilityBookingsFilter filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// bookings_list: today, tomorrow or cancelled.
class GetFacilityBookings
    extends UseCase<List<FacilityBookingEntity>, GetFacilityBookingsParams> {
  const GetFacilityBookings(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<List<FacilityBookingEntity>> call(
          GetFacilityBookingsParams params) =>
      _repository.getBookings(
          compoundId: params.compoundId, filter: params.filter);
}
