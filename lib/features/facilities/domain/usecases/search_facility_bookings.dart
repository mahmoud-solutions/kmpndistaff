import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/facility_backend_entities.dart';
import '../repositories/facilities_repository.dart';

class SearchFacilityBookingsParams extends Equatable {
  const SearchFacilityBookingsParams({
    required this.compoundId,
    required this.query,
  });

  final int compoundId;
  final String query;

  @override
  List<Object?> get props => [compoundId, query];
}

/// search_bookings by resident or unit.
class SearchFacilityBookings
    extends UseCase<List<FacilityBookingEntity>, SearchFacilityBookingsParams> {
  const SearchFacilityBookings(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<List<FacilityBookingEntity>> call(
          SearchFacilityBookingsParams params) =>
      _repository.searchBookings(
          compoundId: params.compoundId, query: params.query);
}
