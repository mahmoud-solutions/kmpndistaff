import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/break_kind.dart';
import '../entities/running_break_entity.dart';
import '../repositories/shift_repository.dart';

class StartMyBreakParams extends Equatable {
  const StartMyBreakParams({
    required this.sessionId,
    required this.kind,
    this.reasonCode,
  });

  final String sessionId;
  final BreakKind kind;

  /// Required by the server for `tech_pause` only.
  final String? reasonCode;

  @override
  List<Object?> get props => [sessionId, kind, reasonCode];
}

/// Starts a break. Fails with `break_running` when one already runs and
/// with `shift_not_running` when the shift was not started or has ended.
class StartMyBreak extends UseCase<RunningBreakEntity, StartMyBreakParams> {
  const StartMyBreak(this._repository);

  final ShiftRepository _repository;

  @override
  ResultFuture<RunningBreakEntity> call(StartMyBreakParams params) =>
      _repository.startMyBreak(
        sessionId: params.sessionId,
        kind: params.kind,
        reasonCode: params.reasonCode,
      );
}
