import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/security_backend_entities.dart';
import '../repositories/security_repository.dart';

class ReportSecurityIncidentParams extends Equatable {
  const ReportSecurityIncidentParams({
    required this.compoundId,
    required this.typeCode,
    required this.place,
    this.description,
  });

  final int compoundId;
  final String typeCode;
  final String place;
  final String? description;

  @override
  List<Object?> get props => [compoundId, typeCode, place, description];
}

/// report_incident from the security supervisor.
class ReportSecurityIncident extends UseCase<SecurityReportedIncidentEntity,
    ReportSecurityIncidentParams> {
  const ReportSecurityIncident(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecurityReportedIncidentEntity> call(
          ReportSecurityIncidentParams params) =>
      _repository.reportIncident(
          compoundId: params.compoundId,
          typeCode: params.typeCode,
          place: params.place,
          description: params.description);
}
