import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_log_event_entity.dart';
import '../repositories/gate_repository.dart';

class GetGateLogParams extends Equatable {
  const GetGateLogParams({
    required this.gateId,
    required this.from,
    required this.to,
    this.filter,
  });

  final int gateId;
  final DateTime from;
  final DateTime to;
  final GateLogFilter? filter;

  @override
  List<Object?> get props => [gateId, from, to, filter];
}

/// gate_log between two moments, newest first.
class GetGateLog extends UseCase<List<GateLogEventEntity>, GetGateLogParams> {
  const GetGateLog(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GateLogEventEntity>> call(GetGateLogParams params) =>
      _repository.getGateLog(
          gateId: params.gateId,
          from: params.from,
          to: params.to,
          filter: params.filter);
}
