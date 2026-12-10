import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_scan_outcome_entity.dart';
import '../repositories/gate_repository.dart';

class CheckPlateParams extends Equatable {
  const CheckPlateParams({
    required this.gateId,
    required this.letters,
    required this.digits,
  });

  final int gateId;
  final String letters;
  final String digits;

  @override
  List<Object?> get props => [gateId, letters, digits];
}

/// gate-scan /plate: a car plate typed at the gate.
class CheckPlate extends UseCase<GateScanOutcomeEntity, CheckPlateParams> {
  const CheckPlate(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateScanOutcomeEntity> call(CheckPlateParams params) =>
      _repository.checkPlate(
          gateId: params.gateId,
          letters: params.letters,
          digits: params.digits);
}
