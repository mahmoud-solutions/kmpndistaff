import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/emergency_repository.dart';

class EndSosCaseParams extends Equatable {
  const EndSosCaseParams({
    required this.caseId,
    required this.outcome,
    required this.note,
    required this.version,
  });

  final String caseId;
  final String outcome;
  final String note;
  final int version;

  @override
  List<Object?> get props => [caseId, outcome, note, version];
}

/// end_sos with an outcome and a note.
class EndSosCase extends UseCase<void, EndSosCaseParams> {
  const EndSosCase(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultVoid call(EndSosCaseParams params) => _repository.endSos(
      caseId: params.caseId,
      outcome: params.outcome,
      note: params.note,
      version: params.version);
}
