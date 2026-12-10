import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_scan_outcome_entity.dart';
import '../repositories/gate_repository.dart';

class ScanPassTokenParams extends Equatable {
  const ScanPassTokenParams({
    required this.gateId,
    required this.token,
  });

  final int gateId;
  final String token;

  @override
  List<Object?> get props => [gateId, token];
}

/// gate-scan /scan: a scanned QR.
class ScanPassToken
    extends UseCase<GateScanOutcomeEntity, ScanPassTokenParams> {
  const ScanPassToken(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateScanOutcomeEntity> call(ScanPassTokenParams params) =>
      _repository.scanPassToken(gateId: params.gateId, token: params.token);
}
