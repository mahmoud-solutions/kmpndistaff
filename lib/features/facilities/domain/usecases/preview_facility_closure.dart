import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/facility_backend_entities.dart';
import '../repositories/facilities_repository.dart';

class PreviewFacilityClosureParams extends Equatable {
  const PreviewFacilityClosureParams({
    required this.facilityId,
    required this.from,
    required this.until,
  });

  final int facilityId;
  final DateTime from;
  final DateTime until;

  @override
  List<Object?> get props => [facilityId, from, until];
}

/// close_facility_preview: the bookings that would be cancelled.
class PreviewFacilityClosure
    extends UseCase<List<FacilityBookingEntity>, PreviewFacilityClosureParams> {
  const PreviewFacilityClosure(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<List<FacilityBookingEntity>> call(
          PreviewFacilityClosureParams params) =>
      _repository.previewClosure(
          facilityId: params.facilityId,
          from: params.from,
          until: params.until);
}
