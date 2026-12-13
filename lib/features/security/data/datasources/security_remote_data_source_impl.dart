import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../../../../core/network/rpc_client.dart';
import '../../../../core/network/storage_files.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/gate_status_entity.dart';
import '../../domain/entities/security_backend_entities.dart';
import '../../domain/entities/security_incident_records.dart';
import 'security_remote_data_source.dart';

/// Section W3-08 of the API guide (the security supervisor).
class SecurityRemoteDataSourceImpl implements SecurityRemoteDataSource {
  SecurityRemoteDataSourceImpl(this._rpc, [this._storage]);

  final RpcClient _rpc;
  final StorageFiles? _storage;

  @override
  Future<List<GateStatusEntity>> getGatesStatus(int compoundId) async {
    // A jsonb array: [{gate_id, name, entries_last_hour,
    // scanner_last_bundle_at}].
    final result = await _rpc.callRpcFunction(
      'gates_status',
      {'p_compound_id': compoundId},
    );
    return [
      if (result is List)
        for (final item in result)
          if (item is Map)
            () {
              final gate = Map<String, dynamic>.from(item);
              final officer = gate.readMapOrNull('officer');
              return GateStatusEntity(
                officerName: officer?.readStringOrNull('name'),
                officerPhone: officer?.readStringOrNull('phone'),
                name: gate.readStringOrNull('name_a') ??
                    gate.readStringOrDefault('name'),
                entriesLastHour: gate.readIntOrNull('entries_last_hour') ?? 0,
                lastBundleAt:
                    gate.readLocalDateTimeOrNull('scanner_last_bundle_at'),
              );
            }(),
    ];
  }

  /// security_home: {open_incidents, night_round_progress: patrol_overview
  /// [{run_id, guard_profile_id, route_key, done, remaining}],
  /// needs_decision: [{profile_id, schedule_id}]}.
  @override
  Future<SecuritySummaryEntity> getSummary(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'security_home',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    var done = 0;
    var total = 0;
    for (final run in json.readListOfMaps('night_round_progress')) {
      final runDone = run.readIntOrNull('done') ?? 0;
      done += runDone;
      total += runDone + (run.readIntOrNull('remaining') ?? 0);
    }
    return SecuritySummaryEntity(
      openIncidentsCount: json.readIntOrNull('open_incidents') ?? 0,
      patrolDoneCount: done,
      patrolTotalCount: total,
      lateGuardProfileIds: [
        for (final late in json.readListOfMaps('needs_decision'))
          if (late.readIntOrNull('profile_id') case final id?) id,
      ],
      recentIncidents: [
        for (final row in json.readListOfMaps('recent_open_incidents'))
          _incidentRowOf(row),
      ],
    );
  }

  /// guards_now: [{profile_id, name, role_key, post_name_a, starts_at,
  /// late, on_break, ...}].
  @override
  Future<List<SecurityGuardNowEntity>> getGuardsNow({
    required int compoundId,
    required SecurityGuardsFilter filter,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('guards_now', {
      'p_compound_id': compoundId,
      'p_filter': filter.code,
    });
    return [
      for (final row in rows)
        SecurityGuardNowEntity(
          profileId: row.readIntOrNull('profile_id') ?? 0,
          roleKey: row.readStringOrDefault('role_key'),
          isOnBreak: row.readBoolOrDefault('on_break'),
          name: row.readStringOrNull('name'),
          postName: row.readStringOrNull('post_name_a'),
          startsAt: row.readLocalDateTimeOrNull('starts_at'),
          isLate: row.readBoolOrDefault('late'),
          phone: row.readStringOrNull('phone'),
        ),
    ];
  }

  /// handovers: [{session_id, profile_id, ended_at, note, unread}].
  @override
  Future<List<SecurityHandoverRowEntity>> getHandovers(int compoundId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'handovers',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        SecurityHandoverRowEntity(
          sessionId: row.readStringOrDefault('session_id'),
          profileId: row.readIntOrNull('profile_id') ?? 0,
          note: row.readStringOrDefault('note'),
          endedAt: row.readLocalDateTimeOrNull('ended_at'),
          isUnread: row.readBoolOrDefault('unread'),
          fromName: row.readStringOrNull('from_name'),
          toName: row.readStringOrNull('to_name'),
          postName: row.readStringOrNull('post_name'),
        ),
    ];
  }

  @override
  Future<void> markHandoverRead(String sessionId) =>
      _rpc.callRpcFunction('mark_handover_read', {'p_session_id': sessionId});

  @override
  Future<void> closeIncident({
    required int incidentId,
    required String outcomeCode,
    required String note,
  }) =>
      _rpc.callRpcFunction('close_incident', {
        'p_incident_id': incidentId,
        'p_outcome_code': outcomeCode,
        'p_note': note.trim(),
      });

  @override
  Future<List<SecurityPatrolRunEntity>> getPatrolOverview(
    int compoundId,
  ) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'patrol_overview',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        SecurityPatrolRunEntity(
          runId: row.readStringOrDefault('run_id'),
          guardProfileId: row.readIntOrNull('guard_profile_id') ?? 0,
          routeKey: row.readStringOrDefault('route_key'),
          done: row.readIntOrNull('done') ?? 0,
          remaining: row.readIntOrNull('remaining') ?? 0,
          guardName: row.readStringOrNull('guard_name'),
          startedAt: row.readLocalDateTimeOrNull('started_at'),
          endedAt: row.readLocalDateTimeOrNull('ended_at'),
        ),
    ];
  }

  @override
  Future<SecurityPatrolDetailEntity> getPatrolDetail(String runId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'my_patrol',
          {'p_run_id': runId},
        ) ??
        const <String, dynamic>{};
    final next = json.readMapOrNull('next_point');
    return SecurityPatrolDetailEntity(
      runId: runId,
      done: json.readIntOrNull('done') ?? 0,
      total: json.readIntOrNull('total') ?? 0,
      nextPointName: next?.readStringOrNull('name'),
      nextPointCheck: next?.readStringOrNull('what_to_check'),
    );
  }

  @override
  Future<SecurityReportedIncidentEntity> reportIncident({
    required int compoundId,
    required String typeCode,
    required String place,
    String? description,
    List<Uint8List> photos = const [],
    bool notifyManagement = false,
    double? latitude,
    double? longitude,
  }) async {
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
          'p_client_id': const Uuid().v7(),
          'p_compound_id': compoundId,
          'p_type_code': typeCode,
          'p_place': place.trim(),
          'p_description': (description?.trim().isEmpty ?? true)
              ? null
              : description!.trim(),
          if (photoPaths.isNotEmpty) 'p_photo_paths': photoPaths,
          'p_notify_management': notifyManagement,
          if (latitude != null && longitude != null) ...{
            'p_latitude': latitude,
            'p_longitude': longitude,
          },
        }) ??
        const <String, dynamic>{};
    return SecurityReportedIncidentEntity(
      incidentId: json.readIntOrNull('incident_id') ?? 0,
      similarOpenIncidentId: json.readIntOrNull('similar_open_incident_id'),
    );
  }

  static SecurityIncidentRowEntity _incidentRowOf(Map<String, dynamic> row) =>
      SecurityIncidentRowEntity(
        id: row.readIntOrNull('id') ?? 0,
        typeCode: row.readStringOrDefault('type_code', 'other_problem'),
        place: row.readStringOrDefault('place'),
        status: row.readStringOrDefault('status', 'open'),
        priority: row.readStringOrDefault('priority', 'normal'),
        createdAt: row.readLocalDateTimeOrNull('created_at'),
        reporterName: row.readStringOrNull('reporter_name'),
        plate: row.readStringOrNull('plate'),
        photoCount: row.readIntOrNull('photo_count') ?? 0,
      );

  @override
  Future<SecurityIncidentsPageEntity> getIncidents({
    required int compoundId,
    required bool isOpen,
  }) async {
    final json = await _rpc.callRpcFunctionReturningObject('incidents_list', {
          'p_compound_id': compoundId,
          'p_status': isOpen ? 'open' : 'closed',
        }) ??
        const <String, dynamic>{};
    return SecurityIncidentsPageEntity(
      openCount: json.readIntOrNull('open_count') ?? 0,
      closedCount: json.readIntOrNull('closed_count') ?? 0,
      items: [
        for (final row in json.readListOfMaps('items')) _incidentRowOf(row),
      ],
    );
  }

  @override
  Future<SecurityIncidentDetailEntity> getIncidentDetail(int incidentId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'incident_detail',
          {'p_incident_id': incidentId},
        ) ??
        const <String, dynamic>{};
    return SecurityIncidentDetailEntity(
      id: json.readIntOrNull('id') ?? incidentId,
      typeCode: json.readStringOrDefault('type_code', 'other_problem'),
      place: json.readStringOrDefault('place'),
      status: json.readStringOrDefault('status', 'open'),
      description: json.readStringOrNull('description'),
      createdAt: json.readLocalDateTimeOrNull('created_at'),
      reporterName: json.readStringOrNull('reporter_name'),
      reporterPhone: json.readStringOrNull('reporter_phone'),
      plate: json.readStringOrNull('plate'),
      gateName: json.readStringOrNull('gate_name'),
      patrolPointName: json.readStringOrNull('patrol_point_name'),
      photoPaths: json.readListOfStrings('photo_paths'),
      outcomeCode: json.readStringOrNull('outcome_code'),
      resolutionNotes: json.readStringOrNull('resolution_notes'),
      cameraId: json.readStringOrNull('camera_id'),
      latitude: json.readDoubleOrNull('latitude'),
      longitude: json.readDoubleOrNull('longitude'),
    );
  }

  @override
  Future<List<SecurityCameraRowEntity>> getCameras(int compoundId) async {
    final result = await _rpc.callRpcFunction(
      'cameras_list',
      {'p_compound_id': compoundId},
    );
    return [
      if (result is List)
        for (final item in result)
          if (item is Map)
            () {
              final camera = Map<String, dynamic>.from(item);
              return SecurityCameraRowEntity(
                id: camera.readStringOrDefault('camera_id'),
                name: camera.readStringOrNull('name_a') ??
                    camera.readStringOrDefault('name_e'),
                area: camera.readStringOrDefault('area', 'other'),
                status: camera.readStringOrDefault('status', 'offline'),
                lastSeenAt: camera.readLocalDateTimeOrNull('last_seen_at'),
              );
            }(),
    ];
  }

  @override
  Future<SecurityReportEntity> getReport({
    required int compoundId,
    required SecurityReportRange range,
  }) async {
    final json = await _rpc.callRpcFunctionReturningObject('security_report', {
          'p_compound_id': compoundId,
          'p_range': range.code,
        }) ??
        const <String, dynamic>{};
    final byHour = List<int>.filled(24, 0);
    for (final row in json.readListOfMaps('entries_by_hour')) {
      final hour = row.readIntOrNull('hour');
      if (hour != null && hour >= 0 && hour < 24) {
        byHour[hour] = row.readIntOrNull('count') ?? 0;
      }
    }
    return SecurityReportEntity(
      entriesTotal: json.readIntOrNull('entries_total') ?? 0,
      refusalsTotal: json.readIntOrNull('refusals_total') ?? 0,
      entriesByHour: byHour,
      incidentsTotal: json.readIntOrNull('incidents_total') ?? 0,
      incidentsClosed: json.readIntOrNull('incidents_closed') ?? 0,
      patrolsTotal: json.readIntOrNull('patrols_total') ?? 0,
      patrolsCompleted: json.readIntOrNull('patrols_completed') ?? 0,
      shiftsTotal: json.readIntOrNull('shifts_total') ?? 0,
      shiftsStarted: json.readIntOrNull('shifts_started') ?? 0,
    );
  }
}
