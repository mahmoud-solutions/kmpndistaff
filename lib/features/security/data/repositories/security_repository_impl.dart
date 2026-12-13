import 'dart:typed_data';

import '../../../../core/result/result.dart';
import '../../domain/entities/gate_status_entity.dart';
import '../../domain/entities/security_backend_entities.dart';
import '../../domain/entities/security_incident_records.dart';
import '../../domain/repositories/security_repository.dart';
import '../datasources/security_remote_data_source.dart';

class SecurityRepositoryImpl implements SecurityRepository {
  SecurityRepositoryImpl(this._remote);

  final SecurityRemoteDataSource _remote;

  @override
  ResultFuture<List<GateStatusEntity>> getGatesStatus(int compoundId) =>
      runAndCatchFailure(() => _remote.getGatesStatus(compoundId));

  @override
  ResultFuture<SecuritySummaryEntity> getSummary(int compoundId) =>
      runAndCatchFailure(() => _remote.getSummary(compoundId));

  @override
  ResultFuture<List<SecurityGuardNowEntity>> getGuardsNow(
          {required int compoundId, required SecurityGuardsFilter filter}) =>
      runAndCatchFailure(
          () => _remote.getGuardsNow(compoundId: compoundId, filter: filter));

  @override
  ResultFuture<List<SecurityHandoverRowEntity>> getHandovers(int compoundId) =>
      runAndCatchFailure(() => _remote.getHandovers(compoundId));

  @override
  ResultVoid markHandoverRead(String sessionId) =>
      runAndCatchFailure(() => _remote.markHandoverRead(sessionId));

  @override
  ResultVoid closeIncident(
          {required int incidentId,
          required String outcomeCode,
          required String note}) =>
      runAndCatchFailure(() => _remote.closeIncident(
          incidentId: incidentId, outcomeCode: outcomeCode, note: note));

  @override
  ResultFuture<List<SecurityPatrolRunEntity>> getPatrolOverview(
          int compoundId) =>
      runAndCatchFailure(() => _remote.getPatrolOverview(compoundId));

  @override
  ResultFuture<SecurityPatrolDetailEntity> getPatrolDetail(String runId) =>
      runAndCatchFailure(() => _remote.getPatrolDetail(runId));

  @override
  ResultFuture<SecurityReportedIncidentEntity> reportIncident(
          {required int compoundId,
          required String typeCode,
          required String place,
          String? description,
          List<Uint8List> photos = const [],
          bool notifyManagement = false,
          double? latitude,
          double? longitude}) =>
      runAndCatchFailure(() => _remote.reportIncident(
          compoundId: compoundId,
          typeCode: typeCode,
          place: place,
          description: description,
          photos: photos,
          notifyManagement: notifyManagement,
          latitude: latitude,
          longitude: longitude));

  @override
  ResultFuture<SecurityIncidentsPageEntity> getIncidents(
          {required int compoundId, required bool isOpen}) =>
      runAndCatchFailure(
          () => _remote.getIncidents(compoundId: compoundId, isOpen: isOpen));

  @override
  ResultFuture<SecurityIncidentDetailEntity> getIncidentDetail(
          int incidentId) =>
      runAndCatchFailure(() => _remote.getIncidentDetail(incidentId));

  @override
  ResultFuture<List<SecurityCameraRowEntity>> getCameras(int compoundId) =>
      runAndCatchFailure(() => _remote.getCameras(compoundId));

  @override
  ResultFuture<SecurityReportEntity> getReport(
          {required int compoundId, required SecurityReportRange range}) =>
      runAndCatchFailure(
          () => _remote.getReport(compoundId: compoundId, range: range));
}
