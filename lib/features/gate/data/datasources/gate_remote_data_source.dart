import 'dart:typed_data';

import '../../domain/entities/gate_courier_entities.dart';
import '../../domain/entities/gate_expected_pass_entity.dart';
import '../../domain/entities/gate_inside_counts_entity.dart';
import '../../domain/entities/gate_inside_entry_entity.dart';
import '../../domain/entities/gate_log_event_entity.dart';
import '../../domain/entities/gate_resident_match_entity.dart';
import '../../domain/entities/gate_scan_outcome_entity.dart';
import '../../domain/entities/gate_walkin_entities.dart';
import '../../domain/entities/gate_incident_type.dart';
import '../../domain/entities/gate_patrol_progress_entity.dart';
import '../../domain/entities/gate_patrol_result.dart';

/// Calls of the Gate feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class GateRemoteDataSource {
  Future<GateScanOutcomeEntity> scanPassToken(
      {required int gateId, required String token});

  Future<GateScanOutcomeEntity> checkPassCode(
      {required int gateId, required String code});

  Future<GateScanOutcomeEntity> checkPlate(
      {required int gateId, required String letters, required String digits});

  Future<void> admitScannedEntry(String scanId);

  Future<void> refuseScannedEntry(
      {required String scanId, required String reasonCode, String? note});

  Future<List<GateExpectedPassEntity>> getExpectedArrivals(int compoundId);

  Future<List<GateInsideEntryEntity>> getInsideNow(int compoundId);

  Future<GateInsideCountsEntity> getInsideNowCounts(int compoundId);

  Future<List<GateLogEventEntity>> getGateLog(
      {required int gateId,
      required DateTime from,
      required DateTime to,
      GateLogFilter? filter});

  Future<List<GateResidentMatchEntity>> searchResidents(
      {required int compoundId, required String query});

  Future<GateWalkinRequestEntity> requestWalkin(
      {required int gateId,
      required int unitId,
      required String visitorName,
      int? hostProfileId,
      String? note});

  Future<List<GatePendingWalkinEntity>> getPendingWalkins(int gateId);

  Future<List<String>> getRecentWalkinVisitors(int unitId);

  Future<void> admitWalkin(String requestId);

  Future<void> cancelWalkin(String requestId);

  Future<void> logWalkinNoAnswer(String requestId);

  Future<List<GateRecentPlateEntity>> getRecentPlates(int gateId);

  Future<GateEmergencyEntity?> getActiveEmergency(int compoundId);

  Future<void> acknowledgeEmergency(
      {required String emergencyId, required int gateId});

  Future<void> logEmergencyVehicle(
      {required int gateId, String? referenceId, String? note});

  Future<void> confirmSosGateOpened(
      {required String sosId, required int gateId});

  /// [photos] (JPEG bytes) are uploaded first, then sent as photo paths.
  Future<int> reportIncident(
      {required int compoundId,
      required GateIncidentType type,
      required String place,
      String? description,
      int? gateId,
      List<Uint8List> photos = const []});

  Future<GatePatrolProgressEntity> startPatrol(String routeKey);

  Future<GatePatrolProgressEntity> scanPatrolPoint(
      {required String runId,
      required String tagCode,
      required GatePatrolResult result});

  Future<List<GateExpectedCourierEntity>> getExpectedCouriers(int compoundId);

  Future<GateCourierExitResultEntity> recordCourierExit(
      {required int gateId, required String courierId});
}
