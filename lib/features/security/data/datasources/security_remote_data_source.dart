import 'dart:typed_data';

import '../../domain/entities/gate_status_entity.dart';
import '../../domain/entities/security_backend_entities.dart';
import '../../domain/entities/security_incident_records.dart';

/// Calls of the Security feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class SecurityRemoteDataSource {
  Future<List<GateStatusEntity>> getGatesStatus(int compoundId);

  Future<SecuritySummaryEntity> getSummary(int compoundId);

  Future<List<SecurityGuardNowEntity>> getGuardsNow(
      {required int compoundId, required SecurityGuardsFilter filter});

  Future<List<SecurityHandoverRowEntity>> getHandovers(int compoundId);

  Future<void> markHandoverRead(String sessionId);

  Future<void> closeIncident(
      {required int incidentId,
      required String outcomeCode,
      required String note});

  Future<List<SecurityPatrolRunEntity>> getPatrolOverview(int compoundId);

  Future<SecurityPatrolDetailEntity> getPatrolDetail(String runId);

  Future<SecurityReportedIncidentEntity> reportIncident(
      {required int compoundId,
      required String typeCode,
      required String place,
      String? description,
      List<Uint8List> photos = const [],
      bool notifyManagement = false,
      double? latitude,
      double? longitude});

  Future<SecurityIncidentsPageEntity> getIncidents(
      {required int compoundId, required bool isOpen});

  Future<SecurityIncidentDetailEntity> getIncidentDetail(int incidentId);

  Future<List<SecurityCameraRowEntity>> getCameras(int compoundId);

  Future<SecurityReportEntity> getReport(
      {required int compoundId, required SecurityReportRange range});
}
