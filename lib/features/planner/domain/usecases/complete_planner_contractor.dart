import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/planner_repository.dart';

class CompletePlannerContractorParams extends Equatable {
  const CompletePlannerContractorParams({
    required this.orderId,
    required this.note,
    required this.version,
  });

  final String orderId;
  final String note;
  final int version;

  @override
  List<Object?> get props => [orderId, note, version];
}

/// plan_contractor_done.
class CompletePlannerContractor
    extends UseCase<void, CompletePlannerContractorParams> {
  const CompletePlannerContractor(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(CompletePlannerContractorParams params) =>
      _repository.completeContractor(
          orderId: params.orderId, note: params.note, version: params.version);
}
