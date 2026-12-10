import 'package:uuid/uuid.dart';

import '../../../../core/network/rpc_client.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/gate_status_entity.dart';
import '../../domain/entities/security_backend_entities.dart';
import 'security_remote_data_source.dart';

/// Section W3-08 of the API guide (the security supervisor).
class SecurityRemoteDataSourceImpl implements SecurityRemoteDataSource {
  SecurityRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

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
              return GateStatusEntity(
                name: gate.readStringOrDefault('name'),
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
    );
  }

  /// guards_now: [{profile_id, role_key, post_id, on_break}].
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
  }) async {
    final json = await _rpc.callRpcFunctionReturningObject('report_incident', {
          'p_client_id': const Uuid().v7(),
          'p_compound_id': compoundId,
          'p_type_code': typeCode,
          'p_place': place.trim(),
          'p_description': (description?.trim().isEmpty ?? true)
              ? null
              : description!.trim(),
        }) ??
        const <String, dynamic>{};
    return SecurityReportedIncidentEntity(
      incidentId: json.readIntOrNull('incident_id') ?? 0,
      similarOpenIncidentId: json.readIntOrNull('similar_open_incident_id'),
    );
  }
}
