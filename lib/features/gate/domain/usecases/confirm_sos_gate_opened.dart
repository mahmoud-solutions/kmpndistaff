import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/gate_repository.dart';

class ConfirmSosGateOpenedParams extends Equatable {
  const ConfirmSosGateOpenedParams({
    required this.sosId,
    required this.gateId,
  });

  final String sosId;
  final int gateId;

  @override
  List<Object?> get props => [sosId, gateId];
}

/// sos_gate_opened for an ambulance.
class ConfirmSosGateOpened extends UseCase<void, ConfirmSosGateOpenedParams> {
  const ConfirmSosGateOpened(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(ConfirmSosGateOpenedParams params) => _repository
      .confirmSosGateOpened(sosId: params.sosId, gateId: params.gateId);
}
