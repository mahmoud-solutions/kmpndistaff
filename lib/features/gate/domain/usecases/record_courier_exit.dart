import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_courier_entities.dart';
import '../repositories/gate_repository.dart';

class RecordCourierExitParams extends Equatable {
  const RecordCourierExitParams({
    required this.gateId,
    required this.courierId,
  });

  final int gateId;
  final String courierId;

  @override
  List<Object?> get props => [gateId, courierId];
}

class RecordCourierExit
    extends UseCase<GateCourierExitResultEntity, RecordCourierExitParams> {
  const RecordCourierExit(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateCourierExitResultEntity> call(
    RecordCourierExitParams params,
  ) =>
      _repository.recordCourierExit(
        gateId: params.gateId,
        courierId: params.courierId,
      );
}
