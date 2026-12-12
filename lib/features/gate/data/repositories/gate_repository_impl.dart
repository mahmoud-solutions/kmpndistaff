import 'dart:typed_data';

import '../../../../core/result/result.dart';
import '../../domain/entities/gate_courier_entities.dart';
import '../../domain/entities/gate_expected_pass_entity.dart';
import '../../domain/entities/gate_inside_counts_entity.dart';
import '../../domain/entities/gate_inside_entry_entity.dart';
import '../../domain/entities/gate_log_event_entity.dart';
import '../../domain/entities/gate_resident_match_entity.dart';
import '../../domain/entities/gate_scan_outcome_entity.dart';
import '../../domain/entities/gate_walkin_entities.dart';
import '../../domain/repositories/gate_repository.dart';
import '../datasources/gate_remote_data_source.dart';
import '../../domain/entities/gate_incident_type.dart';
import '../../domain/entities/gate_patrol_progress_entity.dart';
import '../../domain/entities/gate_patrol_result.dart';

class GateRepositoryImpl implements GateRepository {
  GateRepositoryImpl(this._remote);

  final GateRemoteDataSource _remote;

  @override
  ResultFuture<GateScanOutcomeEntity> scanPassToken(
          {required int gateId, required String token}) =>
      runAndCatchFailure(
          () => _remote.scanPassToken(gateId: gateId, token: token));

  @override
  ResultFuture<GateScanOutcomeEntity> checkPassCode(
          {required int gateId, required String code}) =>
      runAndCatchFailure(
          () => _remote.checkPassCode(gateId: gateId, code: code));

  @override
  ResultFuture<GateScanOutcomeEntity> checkPlate(
          {required int gateId,
          required String letters,
          required String digits}) =>
      runAndCatchFailure(() =>
          _remote.checkPlate(gateId: gateId, letters: letters, digits: digits));

  @override
  ResultVoid admitScannedEntry(String scanId) =>
      runAndCatchFailure(() => _remote.admitScannedEntry(scanId));

  @override
  ResultVoid refuseScannedEntry(
          {required String scanId, required String reasonCode, String? note}) =>
      runAndCatchFailure(() => _remote.refuseScannedEntry(
          scanId: scanId, reasonCode: reasonCode, note: note));

  @override
  ResultFuture<List<GateExpectedPassEntity>> getExpectedArrivals(
          int compoundId) =>
      runAndCatchFailure(() => _remote.getExpectedArrivals(compoundId));

  @override
  ResultFuture<List<GateInsideEntryEntity>> getInsideNow(int compoundId) =>
      runAndCatchFailure(() => _remote.getInsideNow(compoundId));

  @override
  ResultFuture<GateInsideCountsEntity> getInsideNowCounts(int compoundId) =>
      runAndCatchFailure(() => _remote.getInsideNowCounts(compoundId));

  @override
  ResultFuture<List<GateLogEventEntity>> getGateLog(
          {required int gateId,
          required DateTime from,
          required DateTime to,
          GateLogFilter? filter}) =>
      runAndCatchFailure(() => _remote.getGateLog(
          gateId: gateId, from: from, to: to, filter: filter));

  @override
  ResultFuture<List<GateResidentMatchEntity>> searchResidents(
          {required int compoundId, required String query}) =>
      runAndCatchFailure(
          () => _remote.searchResidents(compoundId: compoundId, query: query));

  @override
  ResultFuture<GateWalkinRequestEntity> requestWalkin(
          {required int gateId,
          required int unitId,
          required String visitorName,
          int? hostProfileId,
          String? note}) =>
      runAndCatchFailure(() => _remote.requestWalkin(
          gateId: gateId,
          unitId: unitId,
          visitorName: visitorName,
          hostProfileId: hostProfileId,
          note: note));

  @override
  ResultFuture<List<GatePendingWalkinEntity>> getPendingWalkins(int gateId) =>
      runAndCatchFailure(() => _remote.getPendingWalkins(gateId));

  @override
  ResultFuture<List<String>> getRecentWalkinVisitors(int unitId) =>
      runAndCatchFailure(() => _remote.getRecentWalkinVisitors(unitId));

  @override
  ResultVoid admitWalkin(String requestId) =>
      runAndCatchFailure(() => _remote.admitWalkin(requestId));

  @override
  ResultVoid cancelWalkin(String requestId) =>
      runAndCatchFailure(() => _remote.cancelWalkin(requestId));

  @override
  ResultVoid logWalkinNoAnswer(String requestId) =>
      runAndCatchFailure(() => _remote.logWalkinNoAnswer(requestId));

  @override
  ResultFuture<List<GateRecentPlateEntity>> getRecentPlates(int gateId) =>
      runAndCatchFailure(() => _remote.getRecentPlates(gateId));

  @override
  ResultFuture<GateEmergencyEntity?> getActiveEmergency(int compoundId) =>
      runAndCatchFailure(() => _remote.getActiveEmergency(compoundId));

  @override
  ResultVoid acknowledgeEmergency(
          {required String emergencyId, required int gateId}) =>
      runAndCatchFailure(() => _remote.acknowledgeEmergency(
          emergencyId: emergencyId, gateId: gateId));

  @override
  ResultVoid logEmergencyVehicle(
          {required int gateId, String? referenceId, String? note}) =>
      runAndCatchFailure(() => _remote.logEmergencyVehicle(
          gateId: gateId, referenceId: referenceId, note: note));

  @override
  ResultVoid confirmSosGateOpened(
          {required String sosId, required int gateId}) =>
      runAndCatchFailure(
          () => _remote.confirmSosGateOpened(sosId: sosId, gateId: gateId));

  @override
  ResultFuture<int> reportIncident(
          {required int compoundId,
          required GateIncidentType type,
          required String place,
          String? description,
          int? gateId,
          List<Uint8List> photos = const []}) =>
      runAndCatchFailure(() => _remote.reportIncident(
          compoundId: compoundId,
          type: type,
          place: place,
          description: description,
          gateId: gateId,
          photos: photos));

  @override
  ResultFuture<GatePatrolProgressEntity> startPatrol(String routeKey) =>
      runAndCatchFailure(() => _remote.startPatrol(routeKey));

  @override
  ResultFuture<GatePatrolProgressEntity> scanPatrolPoint(
          {required String runId,
          required String tagCode,
          required GatePatrolResult result}) =>
      runAndCatchFailure(() => _remote.scanPatrolPoint(
          runId: runId, tagCode: tagCode, result: result));

  @override
  ResultFuture<List<GateExpectedCourierEntity>> getExpectedCouriers(
          int compoundId) =>
      runAndCatchFailure(() => _remote.getExpectedCouriers(compoundId));

  @override
  ResultFuture<GateCourierExitResultEntity> recordCourierExit(
          {required int gateId, required String courierId}) =>
      runAndCatchFailure(() =>
          _remote.recordCourierExit(gateId: gateId, courierId: courierId));
}
