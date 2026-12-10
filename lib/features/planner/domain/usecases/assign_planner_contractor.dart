import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/planner_repository.dart';

class AssignPlannerContractorParams extends Equatable {
  const AssignPlannerContractorParams({
    required this.orderId,
    required this.expectedOn,
    required this.note,
    required this.version,
  });

  final String orderId;
  final DateTime expectedOn;
  final String note;
  final int version;

  @override
  List<Object?> get props => [orderId, expectedOn, note, version];
}

/// plan_contractor.
class AssignPlannerContractor
    extends UseCase<void, AssignPlannerContractorParams> {
  const AssignPlannerContractor(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(AssignPlannerContractorParams params) =>
      _repository.assignContractor(
          orderId: params.orderId,
          expectedOn: params.expectedOn,
          note: params.note,
          version: params.version);
}
