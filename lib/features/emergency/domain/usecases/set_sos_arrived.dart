import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/emergency_repository.dart';

class SetSosArrivedParams extends Equatable {
  const SetSosArrivedParams({
    required this.caseId,
    required this.version,
  });

  final String caseId;
  final int version;

  @override
  List<Object?> get props => [caseId, version];
}

/// sos_arrived.
class SetSosArrived extends UseCase<void, SetSosArrivedParams> {
  const SetSosArrived(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultVoid call(SetSosArrivedParams params) =>
      _repository.setArrived(caseId: params.caseId, version: params.version);
}
