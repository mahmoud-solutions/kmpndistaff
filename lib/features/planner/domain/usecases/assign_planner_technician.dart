import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/planner_repository.dart';

class AssignPlannerTechnicianParams extends Equatable {
  const AssignPlannerTechnicianParams({
    required this.orderId,
    required this.technicianProfileId,
    required this.version,
  });

  final String orderId;
  final int technicianProfileId;
  final int version;

  @override
  List<Object?> get props => [orderId, technicianProfileId, version];
}

class AssignPlannerTechnician
    extends UseCase<void, AssignPlannerTechnicianParams> {
  const AssignPlannerTechnician(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(AssignPlannerTechnicianParams params) =>
      _repository.assignTechnician(
          orderId: params.orderId,
          technicianProfileId: params.technicianProfileId,
          version: params.version);
}
