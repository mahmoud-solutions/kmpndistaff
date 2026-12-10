import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/emergency_repository.dart';

class SetSosOnTheWayParams extends Equatable {
  const SetSosOnTheWayParams({
    required this.caseId,
    required this.version,
  });

  final String caseId;
  final int version;

  @override
  List<Object?> get props => [caseId, version];
}

/// sos_on_the_way.
class SetSosOnTheWay extends UseCase<void, SetSosOnTheWayParams> {
  const SetSosOnTheWay(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultVoid call(SetSosOnTheWayParams params) =>
      _repository.setOnTheWay(caseId: params.caseId, version: params.version);
}
