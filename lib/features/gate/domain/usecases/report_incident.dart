import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_incident_type.dart';
import '../repositories/gate_repository.dart';

class ReportIncidentParams extends Equatable {
  const ReportIncidentParams({
    required this.compoundId,
    required this.type,
    required this.place,
    this.description,
    this.gateId,
  });

  final int compoundId;
  final GateIncidentType type;
  final String place;
  final String? description;
  final int? gateId;

  @override
  List<Object?> get props => [compoundId, type, place, description, gateId];
}

/// report_incident: the report reaches the security supervisor. Returns the
/// incident id.
class ReportIncident extends UseCase<int, ReportIncidentParams> {
  const ReportIncident(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<int> call(ReportIncidentParams params) {
    final description = params.description?.trim();
    return _repository.reportIncident(
      compoundId: params.compoundId,
      type: params.type,
      place: params.place.trim(),
      description:
          description == null || description.isEmpty ? null : description,
      gateId: params.gateId,
    );
  }
}
