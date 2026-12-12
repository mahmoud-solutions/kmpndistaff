import 'dart:typed_data';

import '../../../../core/result/result.dart';
import '../entities/gate_courier_entities.dart';
import '../entities/gate_expected_pass_entity.dart';
import '../entities/gate_inside_counts_entity.dart';
import '../entities/gate_inside_entry_entity.dart';
import '../entities/gate_log_event_entity.dart';
import '../entities/gate_resident_match_entity.dart';
import '../entities/gate_scan_outcome_entity.dart';
import '../entities/gate_walkin_entities.dart';
import '../entities/gate_incident_type.dart';
import '../entities/gate_patrol_progress_entity.dart';
import '../entities/gate_patrol_result.dart';

abstract interface class GateRepository {
  /// gate-scan /scan: a scanned QR.
  ResultFuture<GateScanOutcomeEntity> scanPassToken(
      {required int gateId, required String token});

  /// gate-scan /code: a code typed by the officer.
  ResultFuture<GateScanOutcomeEntity> checkPassCode(
      {required int gateId, required String code});

  /// gate-scan /plate: a car plate typed at the gate.
  ResultFuture<GateScanOutcomeEntity> checkPlate(
      {required int gateId, required String letters, required String digits});

  /// admit_entry: within 10 minutes of the scan.
  ResultVoid admitScannedEntry(String scanId);

  /// refuse_entry with id_mismatch, resident_asked_block, other or the scan's reason.
  ResultVoid refuseScannedEntry(
      {required String scanId, required String reasonCode, String? note});

  /// expected_arrivals in the next 3 hours.
  ResultFuture<List<GateExpectedPassEntity>> getExpectedArrivals(
      int compoundId);

  /// inside_now.
  ResultFuture<List<GateInsideEntryEntity>> getInsideNow(int compoundId);

  /// inside_now_counts.
  ResultFuture<GateInsideCountsEntity> getInsideNowCounts(int compoundId);

  /// gate_log between two moments, newest first.
  ResultFuture<List<GateLogEventEntity>> getGateLog(
      {required int gateId,
      required DateTime from,
      required DateTime to,
      GateLogFilter? filter});

  /// search_residents by name or unit.
  ResultFuture<List<GateResidentMatchEntity>> searchResidents(
      {required int compoundId, required String query});

  /// request_walkin: asks the unit's adults to approve.
  ResultFuture<GateWalkinRequestEntity> requestWalkin(
      {required int gateId,
      required int unitId,
      required String visitorName,
      int? hostProfileId,
      String? note});

  /// pending_walkins of the gate.
  ResultFuture<List<GatePendingWalkinEntity>> getPendingWalkins(int gateId);

  /// recent_walkin_visitors of a unit, for quick chips.
  ResultFuture<List<String>> getRecentWalkinVisitors(int unitId);

  /// admit_walkin after the resident approved.
  ResultVoid admitWalkin(String requestId);

  /// cancel_walkin while it still waits.
  ResultVoid cancelWalkin(String requestId);

  /// log_walkin_no_answer after a timeout.
  ResultVoid logWalkinNoAnswer(String requestId);

  /// recent_plates of the gate.
  ResultFuture<List<GateRecentPlateEntity>> getRecentPlates(int gateId);

  /// active_emergency_info: null when there is none.
  ResultFuture<GateEmergencyEntity?> getActiveEmergency(int compoundId);

  /// acknowledge_emergency at this gate.
  ResultVoid acknowledgeEmergency(
      {required String emergencyId, required int gateId});

  /// log_emergency_vehicle (ambulance, fire truck), even in lockdown.
  ResultVoid logEmergencyVehicle(
      {required int gateId, String? referenceId, String? note});

  /// sos_gate_opened for an ambulance.
  ResultVoid confirmSosGateOpened({required String sosId, required int gateId});

  /// report_incident: returns the incident id.
  ResultFuture<int> reportIncident(
      {required int compoundId,
      required GateIncidentType type,
      required String place,
      String? description,
      int? gateId,
      List<Uint8List> photos = const []});

  /// start_patrol (or the run already going) and its progress.
  ResultFuture<GatePatrolProgressEntity> startPatrol(String routeKey);

  /// scan_patrol_point and the run's new progress.
  ResultFuture<GatePatrolProgressEntity> scanPatrolPoint(
      {required String runId,
      required String tagCode,
      required GatePatrolResult result});

  ResultFuture<List<GateExpectedCourierEntity>> getExpectedCouriers(
      int compoundId);

  ResultFuture<GateCourierExitResultEntity> recordCourierExit(
      {required int gateId, required String courierId});
}
