import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/planner_repository.dart';

class SendAnotherTechnicianParams extends Equatable {
  const SendAnotherTechnicianParams({
    required this.orderId,
    required this.version,
  });

  final String orderId;
  final int version;

  @override
  List<Object?> get props => [orderId, version];
}

/// plan_another_technician.
class SendAnotherTechnician extends UseCase<void, SendAnotherTechnicianParams> {
  const SendAnotherTechnician(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(SendAnotherTechnicianParams params) => _repository
      .sendAnotherTechnician(orderId: params.orderId, version: params.version);
}
