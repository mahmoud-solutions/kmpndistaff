import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/security_repository.dart';

class CloseIncidentParams extends Equatable {
  const CloseIncidentParams({
    required this.incidentId,
    required this.outcomeCode,
    required this.note,
  });

  final int incidentId;
  final String outcomeCode;
  final String note;

  @override
  List<Object?> get props => [incidentId, outcomeCode, note];
}

/// close_incident with outcome code and note.
class CloseIncident extends UseCase<void, CloseIncidentParams> {
  const CloseIncident(this._repository);

  final SecurityRepository _repository;

  @override
  ResultVoid call(CloseIncidentParams params) => _repository.closeIncident(
      incidentId: params.incidentId,
      outcomeCode: params.outcomeCode,
      note: params.note);
}
