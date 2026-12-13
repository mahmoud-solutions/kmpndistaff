import 'dart:typed_data';

import '../../../../core/result/result.dart';
import '../entities/gate_status_entity.dart';
import '../entities/security_backend_entities.dart';
import '../entities/security_incident_records.dart';

abstract interface class SecurityRepository {
  /// gates_status: entries in the last hour and the scanner's last download.
  ResultFuture<List<GateStatusEntity>> getGatesStatus(int compoundId);

  /// security_home.
  ResultFuture<SecuritySummaryEntity> getSummary(int compoundId);

  /// guards_now: the guards on shift now.
  ResultFuture<List<SecurityGuardNowEntity>> getGuardsNow(
      {required int compoundId, required SecurityGuardsFilter filter});

  /// handovers: handover notes, newest first.
  ResultFuture<List<SecurityHandoverRowEntity>> getHandovers(int compoundId);

  /// mark_handover_read.
  ResultVoid markHandoverRead(String sessionId);

  /// close_incident with outcome code and note.
  ResultVoid closeIncident(
      {required int incidentId,
      required String outcomeCode,
      required String note});

  /// patrol_overview: today's patrol runs.
  ResultFuture<List<SecurityPatrolRunEntity>> getPatrolOverview(int compoundId);

  /// my_patrol: progress and next point for a patrol run.
  ResultFuture<SecurityPatrolDetailEntity> getPatrolDetail(String runId);

  /// report_incident from the security supervisor.
  ResultFuture<SecurityReportedIncidentEntity> reportIncident(
      {required int compoundId,
      required String typeCode,
      required String place,
      String? description,
      List<Uint8List> photos = const [],
      bool notifyManagement = false,
      double? latitude,
      double? longitude});

  ResultFuture<SecurityIncidentsPageEntity> getIncidents(
      {required int compoundId, required bool isOpen});

  ResultFuture<SecurityIncidentDetailEntity> getIncidentDetail(int incidentId);

  ResultFuture<List<SecurityCameraRowEntity>> getCameras(int compoundId);

  ResultFuture<SecurityReportEntity> getReport(
      {required int compoundId, required SecurityReportRange range});
}
