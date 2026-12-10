import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class SuspendUnitParams extends Equatable {
  const SuspendUnitParams({
    required this.unitId,
    required this.kind,
    required this.startsOn,
    this.endsOn,
  });

  final int unitId;
  final String kind;
  final String startsOn;
  final String? endsOn;

  @override
  List<Object?> get props => [unitId, kind, startsOn, endsOn];
}

/// suspend_unit.
class SuspendUnit extends UseCase<void, SuspendUnitParams> {
  const SuspendUnit(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(SuspendUnitParams params) => _repository.suspendUnit(
      unitId: params.unitId,
      kind: params.kind,
      startsOn: params.startsOn,
      endsOn: params.endsOn);
}
