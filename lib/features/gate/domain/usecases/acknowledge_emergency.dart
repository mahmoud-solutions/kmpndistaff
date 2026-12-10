import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/gate_repository.dart';

class AcknowledgeEmergencyParams extends Equatable {
  const AcknowledgeEmergencyParams({
    required this.emergencyId,
    required this.gateId,
  });

  final String emergencyId;
  final int gateId;

  @override
  List<Object?> get props => [emergencyId, gateId];
}

/// acknowledge_emergency at this gate.
class AcknowledgeEmergency extends UseCase<void, AcknowledgeEmergencyParams> {
  const AcknowledgeEmergency(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(AcknowledgeEmergencyParams params) =>
      _repository.acknowledgeEmergency(
          emergencyId: params.emergencyId, gateId: params.gateId);
}
