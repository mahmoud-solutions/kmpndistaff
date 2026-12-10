import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/gate_repository.dart';

class LogEmergencyVehicleParams extends Equatable {
  const LogEmergencyVehicleParams({
    required this.gateId,
    this.referenceId,
    this.note,
  });

  final int gateId;
  final String? referenceId;
  final String? note;

  @override
  List<Object?> get props => [gateId, referenceId, note];
}

/// log_emergency_vehicle (ambulance, fire truck), even in lockdown.
class LogEmergencyVehicle extends UseCase<void, LogEmergencyVehicleParams> {
  const LogEmergencyVehicle(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(LogEmergencyVehicleParams params) =>
      _repository.logEmergencyVehicle(
          gateId: params.gateId,
          referenceId: params.referenceId,
          note: params.note);
}
