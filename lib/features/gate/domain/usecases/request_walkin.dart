import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_walkin_entities.dart';
import '../repositories/gate_repository.dart';

class RequestWalkinParams extends Equatable {
  const RequestWalkinParams({
    required this.gateId,
    required this.unitId,
    required this.visitorName,
    this.hostProfileId,
    this.note,
  });

  final int gateId;
  final int unitId;
  final String visitorName;
  final int? hostProfileId;
  final String? note;

  @override
  List<Object?> get props => [gateId, unitId, visitorName, hostProfileId, note];
}

/// request_walkin: asks the unit's adults to approve.
class RequestWalkin
    extends UseCase<GateWalkinRequestEntity, RequestWalkinParams> {
  const RequestWalkin(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateWalkinRequestEntity> call(RequestWalkinParams params) =>
      _repository.requestWalkin(
          gateId: params.gateId,
          unitId: params.unitId,
          visitorName: params.visitorName,
          hostProfileId: params.hostProfileId,
          note: params.note);
}
