import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../../../../core/network/edge_function_client.dart';
import '../../../../core/network/rpc_client.dart';
import '../../../../core/network/storage_files.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/gate_courier_entities.dart';
import '../../domain/entities/gate_expected_pass_entity.dart';
import '../../domain/entities/gate_inside_counts_entity.dart';
import '../../domain/entities/gate_inside_entry_entity.dart';
import '../../domain/entities/gate_log_event_entity.dart';
import '../../domain/entities/gate_resident_match_entity.dart';
import '../../domain/entities/gate_scan_outcome_entity.dart';
import '../../domain/entities/gate_walkin_entities.dart';
import '../models/gate_rows_model.dart';
import '../models/gate_scan_outcome_model.dart';
import 'gate_remote_data_source.dart';
import '../../domain/entities/gate_incident_type.dart';
import '../../domain/entities/gate_patrol_progress_entity.dart';
import '../../domain/entities/gate_patrol_result.dart';

/// Sections W3-01, W3-04 to W3-07 of the API guide (the gate officer).
class GateRemoteDataSourceImpl implements GateRemoteDataSource {
  GateRemoteDataSourceImpl(this._rpc, this._functions, [this._storage]);

  final RpcClient _rpc;
  final EdgeFunctionClient _functions;

  /// Needed only to upload incident photos.
  final StorageFiles? _storage;

  /// Scan ids and walk-in ids are made by the app (idempotency keys).
  static String _newId() => const Uuid().v7();

  static String _now() => DateTime.now().toUtc().toIso8601String();

  Future<GateScanOutcomeEntity> _scan(String path, DataMap body) async {
    final scanId = _newId();
    final data = await _functions.invokeEdgeFunction(
      path,
      body: {...body, 'scan_id': scanId, 'scanned_at': _now()},
    );
    return GateScanOutcomeModel.fromJson(data, scanId: scanId);
  }

  @override
  Future<GateScanOutcomeEntity> scanPassToken({
    required int gateId,
    required String token,
  }) =>
      _scan('gate-scan/scan', {'gate_id': gateId, 'token': token});

  @override
  Future<GateScanOutcomeEntity> checkPassCode({
    required int gateId,
    required String code,
  }) =>
      _scan('gate-scan/code', {'gate_id': gateId, 'code': code.trim()});

  /// `gate-scan` has no /plate: the plate is checked by `record_plate`,
  /// which needs the officer's own profile id (`auth_profile_id`).
  @override
  Future<GateScanOutcomeEntity> checkPlate({
    required int gateId,
    required String letters,
    required String digits,
  }) async {
    final scanId = _newId();
    final officerProfileId =
        await _rpc.callRpcFunctionReturningScalar<int>('auth_profile_id');
    final data = await _rpc.callRpcFunction('record_plate', {
      'p_actor_profile_id': officerProfileId,
      'p_scan_id': scanId,
      'p_gate_id': gateId,
      'p_plate_letters': letters.trim(),
      'p_plate_digits': digits.trim(),
      'p_scanned_at': _now(),
    });
    return GateScanOutcomeModel.fromJson(data, scanId: scanId);
  }

  @override
  Future<void> admitScannedEntry(String scanId) =>
      _rpc.callRpcFunction('admit_entry', {'p_scan_id': scanId});

  @override
  Future<void> refuseScannedEntry({
    required String scanId,
    required String reasonCode,
    String? note,
  }) =>
      _rpc.callRpcFunction('refuse_entry', {
        'p_scan_id': scanId,
        'p_reason_code': reasonCode,
        'p_note': (note?.trim().isEmpty ?? true) ? null : note!.trim(),
      });

  @override
  Future<List<GateExpectedPassEntity>> getExpectedArrivals(
    int compoundId,
  ) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'expected_arrivals',
      {'p_compound_id': compoundId},
    );
    return rows.map(GateRowsModel.expectedPass).toList(growable: false);
  }

  @override
  Future<List<GateInsideEntryEntity>> getInsideNow(int compoundId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'inside_now',
      {'p_compound_id': compoundId},
    );
    return rows.map(GateRowsModel.insideEntry).toList(growable: false);
  }

  @override
  Future<GateInsideCountsEntity> getInsideNowCounts(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
      'inside_now_counts',
      {'p_compound_id': compoundId},
    );
    return GateRowsModel.insideCounts(json);
  }

  @override
  Future<List<GateLogEventEntity>> getGateLog({
    required int gateId,
    required DateTime from,
    required DateTime to,
    GateLogFilter? filter,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('gate_log', {
      'p_gate_id': gateId,
      'p_from': from.toUtc().toIso8601String(),
      'p_to': to.toUtc().toIso8601String(),
      'p_filter': filter?.code,
    });
    return rows.map(GateRowsModel.logEvent).toList(growable: false);
  }

  @override
  Future<List<GateResidentMatchEntity>> searchResidents({
    required int compoundId,
    required String query,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('search_residents', {
      'p_compound_id': compoundId,
      'p_query': query.trim(),
    });
    return rows.map(GateRowsModel.residentMatch).toList(growable: false);
  }

  @override
  Future<GateWalkinRequestEntity> requestWalkin({
    required int gateId,
    required int unitId,
    required String visitorName,
    int? hostProfileId,
    String? note,
  }) async {
    final requestId = _newId();
    final json = await _rpc.callRpcFunctionReturningObject('request_walkin', {
      'p_id': requestId,
      'p_gate_id': gateId,
      'p_unit_id': unitId,
      'p_visitor_name': visitorName.trim(),
      'p_host_profile_id': hostProfileId,
      'p_note': (note?.trim().isEmpty ?? true) ? null : note!.trim(),
    });
    return GateWalkinRequestEntity(
      requestId:
          json?.readMapOrNull('request')?.readStringOrNull('id') ?? requestId,
      hostPhone: json?.readStringOrNull('host_phone'),
    );
  }

  @override
  Future<List<GatePendingWalkinEntity>> getPendingWalkins(int gateId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'pending_walkins',
      {'p_gate_id': gateId},
    );
    return rows.map(GateRowsModel.pendingWalkin).toList(growable: false);
  }

  @override
  Future<List<String>> getRecentWalkinVisitors(int unitId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'recent_walkin_visitors',
      {'p_unit_id': unitId},
    );
    return [
      for (final row in rows)
        if (row.readStringOrNull('visitor_name') case final name?) name,
    ];
  }

  @override
  Future<void> admitWalkin(String requestId) =>
      _rpc.callRpcFunction('admit_walkin', {
        'p_request_id': requestId,
        'p_scan_id': _newId(),
      });

  @override
  Future<void> cancelWalkin(String requestId) =>
      _rpc.callRpcFunction('cancel_walkin', {'p_request_id': requestId});

  @override
  Future<void> logWalkinNoAnswer(String requestId) =>
      _rpc.callRpcFunction('log_walkin_no_answer', {'p_request_id': requestId});

  @override
  Future<List<GateRecentPlateEntity>> getRecentPlates(int gateId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'recent_plates',
      {'p_gate_id': gateId},
    );
    return rows.map(GateRowsModel.recentPlate).toList(growable: false);
  }

  @override
  Future<GateEmergencyEntity?> getActiveEmergency(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
      'active_emergency_info',
      {'p_compound_id': compoundId},
    );
    return GateRowsModel.emergency(json);
  }

  @override
  Future<void> acknowledgeEmergency({
    required String emergencyId,
    required int gateId,
  }) =>
      _rpc.callRpcFunction('acknowledge_emergency', {
        'p_emergency_id': emergencyId,
        'p_gate_id': gateId,
      });

  @override
  Future<void> logEmergencyVehicle({
    required int gateId,
    String? referenceId,
    String? note,
  }) =>
      _rpc.callRpcFunction('log_emergency_vehicle', {
        'p_gate_id': gateId,
        'p_reference_id': referenceId,
        'p_note': note,
      });

  @override
  Future<void> confirmSosGateOpened({
    required String sosId,
    required int gateId,
  }) =>
      _rpc.callRpcFunction('sos_gate_opened', {
        'p_id': sosId,
        'p_gate_id': gateId,
      });

  /// report_incident: {incident_id, similar_open_incident_id}.
  @override
  Future<int> reportIncident({
    required int compoundId,
    required GateIncidentType type,
    required String place,
    String? description,
    int? gateId,
    List<Uint8List> photos = const [],
  }) async {
    // gate-captures/{compound}/incidents/{uuid}.jpg (security staff only).
    final storage = _storage;
    if (photos.isNotEmpty && storage == null) {
      throw StateError('reportIncident: no storage to upload photos');
    }
    final photoPaths = <String>[
      for (final bytes in photos)
        await storage!.upload(
          bucket: StorageFiles.gateCaptures,
          path: '$compoundId/incidents/${const Uuid().v4()}.jpg',
          bytes: bytes,
          contentType: 'image/jpeg',
        ),
    ];
    final json = await _rpc.callRpcFunctionReturningObject('report_incident', {
      'p_client_id': _newId(),
      'p_compound_id': compoundId,
      'p_type_code': type.code,
      'p_place': place,
      'p_description': description,
      'p_gate_id': gateId,
      if (photoPaths.isNotEmpty) 'p_photo_paths': photoPaths,
    });
    final incidentId = json?.readIntOrNull('incident_id');
    if (incidentId == null) {
      throw const FormatException('report_incident: no incident id');
    }
    return incidentId;
  }

  /// start_patrol returns the patrol_runs row; my_patrol returns
  /// {done, total, next_point: {name, what_to_check} | null}.
  @override
  Future<GatePatrolProgressEntity> startPatrol(String routeKey) async {
    final run = await _rpc.callRpcFunctionReturningObject(
      'start_patrol',
      {'p_route_key': routeKey},
    );
    final runId = run?.readStringOrNull('id');
    if (runId == null) throw const FormatException('start_patrol: no run id');
    return _patrolProgress(runId);
  }

  @override
  Future<GatePatrolProgressEntity> scanPatrolPoint({
    required String runId,
    required String tagCode,
    required GatePatrolResult result,
  }) async {
    await _rpc.callRpcFunction('scan_patrol_point', {
      'p_id': _newId(),
      'p_run_id': runId,
      'p_tag_code': tagCode,
      'p_result': result.code,
      'p_scanned_at': _now(),
    });
    return _patrolProgress(runId);
  }

  Future<GatePatrolProgressEntity> _patrolProgress(String runId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'my_patrol',
          {'p_run_id': runId},
        ) ??
        const <String, dynamic>{};
    final next = json.readMapOrNull('next_point');
    return GatePatrolProgressEntity(
      runId: runId,
      doneCount: json.readIntOrNull('done') ?? 0,
      totalCount: json.readIntOrNull('total') ?? 0,
      nextPointName: next?.readStringOrNull('name'),
      nextPointCheck: next?.readStringOrNull('what_to_check'),
    );
  }

  @override
  Future<List<GateExpectedCourierEntity>> getExpectedCouriers(
    int compoundId,
  ) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'expected_couriers',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        GateExpectedCourierEntity(
          courierId: row.readStringOrDefault('courier_id'),
          courierName: row.readStringOrDefault('courier_name'),
          photoPath: row.readStringOrNull('photo_path'),
          shopId: row.readStringOrNull('shop_id'),
          shopName: row.readStringOrNull('shop_name'),
          deliveriesCount: row.readListOfMaps('deliveries').length,
          windowEndsAt: row.readLocalDateTimeOrNull('window_ends_at'),
        ),
    ];
  }

  @override
  Future<GateCourierExitResultEntity> recordCourierExit({
    required int gateId,
    required String courierId,
  }) async {
    final actorProfileId =
        await _rpc.callRpcFunctionReturningScalar<int>('auth_profile_id');
    final json = await _rpc.callRpcFunctionReturningObject(
          'record_courier_exit',
          {
            'p_actor_profile_id': actorProfileId,
            'p_scan_id': _newId(),
            'p_gate_id': gateId,
            'p_courier_id': courierId,
            'p_scanned_at': _now(),
          },
        ) ??
        const <String, dynamic>{};
    return GateCourierExitResultEntity(
      gateEventId: json.readStringOrDefault('gate_event_id'),
      courierId: json.readStringOrDefault('courier_id', courierId),
      closedPermits: json.readIntOrNull('closed_permits') ?? 0,
      openPermits: json.readIntOrNull('open_permits') ?? 0,
      duplicate: json.readBoolOrDefault('duplicate'),
    );
  }
}
