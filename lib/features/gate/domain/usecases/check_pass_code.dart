import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_scan_outcome_entity.dart';
import '../repositories/gate_repository.dart';

class CheckPassCodeParams extends Equatable {
  const CheckPassCodeParams({
    required this.gateId,
    required this.code,
  });

  final int gateId;
  final String code;

  @override
  List<Object?> get props => [gateId, code];
}

/// gate-scan /code: a code typed by the officer.
class CheckPassCode
    extends UseCase<GateScanOutcomeEntity, CheckPassCodeParams> {
  const CheckPassCode(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateScanOutcomeEntity> call(CheckPassCodeParams params) =>
      _repository.checkPassCode(gateId: params.gateId, code: params.code);
}
