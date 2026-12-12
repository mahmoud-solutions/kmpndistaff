import 'package:uuid/uuid.dart';

import '../../../../core/network/rpc_client.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/sos_case_entity.dart';
import 'emergency_remote_data_source.dart';

/// Section W3-06 of the API guide (compound emergency and medical SOS).
class EmergencyRemoteDataSourceImpl implements EmergencyRemoteDataSource {
  EmergencyRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  static SosCaseEntity _caseOf(DataMap json) => SosCaseEntity(
        id: json.readStringOrDefault('id'),
        status: SosCaseStatus.fromCode(json.readStringOrNull('status')),
        version: json.readIntOrNull('version') ?? 0,
        unitName: json.readStringOrNull('unit_name'),
        raisedByName: json.readStringOrNull('raised_by_name'),
        raisedByPhone: json.readStringOrNull('raised_by_phone'),
        nearestGateId: json.readIntOrNull('nearest_gate_id'),
        nearestGateName: json.readStringOrNull('nearest_gate_name'),
        outcome: json.readStringOrNull('outcome'),
        note: json.readStringOrNull('note'),
        raisedAt: json.readLocalDateTimeOrNull('raised_at'),
        gateOpenRequestedAt:
            json.readLocalDateTimeOrNull('gate_open_requested_at'),
        gateOpenedAt: json.readLocalDateTimeOrNull('gate_opened_at'),
        endedAt: json.readLocalDateTimeOrNull('ended_at'),
        durationSeconds: json.readIntOrNull('duration_seconds'),
      );

  @override
  Future<List<SosCaseEntity>> getCases({
    required int compoundId,
    required bool openOnly,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('emergency_cases', {
      'p_compound_id': compoundId,
      'p_open': openOnly,
    });
    return rows.map(_caseOf).toList(growable: false);
  }

  @override
  Future<CompoundEmergencyEntity?> getActiveEmergency(int compoundId) async {
    final info = await _rpc.callRpcFunctionReturningObject(
      'active_emergency_info',
      {'p_compound_id': compoundId},
    );
    // {emergency_id, kind, place, declared_at, declared_by_name} or null.
    final emergencyId = info?.readStringOrNull('emergency_id');
    if (info == null || emergencyId == null) return null;
    final status = await _rpc.callRpcFunctionReturningObject(
      'emergency_status',
      {'p_emergency_id': emergencyId},
    );
    final missingGates = status?.readListOfMaps('missing') ?? const <DataMap>[];
    final firstOfficer = missingGates
        .map((gate) => gate.readMapOrNull('officer'))
        .where((officer) => officer != null)
        .firstOrNull;
    final missing = [
      for (final gate in missingGates)
        if (gate.readStringOrNull('gate_name_a') ??
                gate.readStringOrNull('gate_name')
            case final name?)
          name,
    ];
    return CompoundEmergencyEntity(
      emergencyId: emergencyId,
      kind: info.readStringOrNull('kind'),
      place: info.readStringOrNull('place'),
      declaredAt: info.readLocalDateTimeOrNull('declared_at'),
      declaredByName: info.readStringOrNull('declared_by_name'),
      acknowledgedGates: status?.readIntOrNull('acknowledged') ?? 0,
      totalGates: status?.readIntOrNull('total') ?? 0,
      missingGateNames: missing,
      missingOfficerName: firstOfficer?.readStringOrNull('name'),
      missingOfficerPhone: firstOfficer?.readStringOrNull('phone'),
    );
  }

  @override
  Future<String> declareEmergency({
    required int compoundId,
    required String kind,
    required String place,
    required String message,
    required bool pausePasses,
  }) async {
    final id = const Uuid().v7();
    final row = await _rpc.callRpcFunctionReturningObject('declare_emergency', {
      'p_id': id,
      'p_compound_id': compoundId,
      'p_kind': kind,
      'p_place': place.trim(),
      'p_message': message.trim(),
      'p_pause_passes': pausePasses,
    });
    return row?.readStringOrNull('id') ?? id;
  }

  @override
  Future<void> endEmergency(String emergencyId) =>
      _rpc.callRpcFunction('end_emergency', {'p_emergency_id': emergencyId});

  @override
  Future<void> setOnTheWay({required String caseId, required int version}) =>
      _rpc.callRpcFunction('sos_on_the_way', {
        'p_id': caseId,
        'p_expected_version': version,
      });

  @override
  Future<void> setArrived({required String caseId, required int version}) =>
      _rpc.callRpcFunction('sos_arrived', {
        'p_id': caseId,
        'p_expected_version': version,
      });

  @override
  Future<void> requestGateOpen(String caseId) =>
      _rpc.callRpcFunction('sos_request_gate_open', {'p_id': caseId});

  @override
  Future<void> endSos({
    required String caseId,
    required String outcome,
    required String note,
    required int version,
  }) =>
      _rpc.callRpcFunction('end_sos', {
        'p_id': caseId,
        'p_outcome': outcome,
        'p_note': note.trim(),
        'p_expected_version': version,
      });
}
