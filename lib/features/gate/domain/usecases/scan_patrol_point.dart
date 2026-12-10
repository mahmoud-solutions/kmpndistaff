import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_patrol_progress_entity.dart';
import '../entities/gate_patrol_result.dart';
import '../repositories/gate_repository.dart';

class ScanPatrolPointParams extends Equatable {
  const ScanPatrolPointParams({
    required this.runId,
    required this.tagCode,
    this.result = GatePatrolResult.ok,
  });

  final String runId;
  final String tagCode;
  final GatePatrolResult result;

  @override
  List<Object?> get props => [runId, tagCode, result];
}

/// scan_patrol_point, then the run's new progress. Fails with `wrong_tag`
/// when the tag is not on this route.
class ScanPatrolPoint
    extends UseCase<GatePatrolProgressEntity, ScanPatrolPointParams> {
  const ScanPatrolPoint(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GatePatrolProgressEntity> call(ScanPatrolPointParams params) =>
      _repository.scanPatrolPoint(
        runId: params.runId,
        tagCode: params.tagCode.trim(),
        result: params.result,
      );
}
