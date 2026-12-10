import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/facilities_repository.dart';

class CloseFacilityParams extends Equatable {
  const CloseFacilityParams({
    required this.facilityId,
    required this.reasonCode,
    required this.from,
    required this.until,
  });

  final int facilityId;
  final String reasonCode;
  final DateTime from;
  final DateTime until;

  @override
  List<Object?> get props => [facilityId, reasonCode, from, until];
}

/// close_facility (irreversible: cancels and refunds the bookings).
class CloseFacility extends UseCase<void, CloseFacilityParams> {
  const CloseFacility(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultVoid call(CloseFacilityParams params) => _repository.closeFacility(
      facilityId: params.facilityId,
      reasonCode: params.reasonCode,
      from: params.from,
      until: params.until);
}
