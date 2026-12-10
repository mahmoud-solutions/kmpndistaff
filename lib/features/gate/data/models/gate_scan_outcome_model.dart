import '../../../../core/utils/json_x.dart';
import '../../domain/entities/gate_scan_decision.dart';
import '../../domain/entities/gate_scan_outcome_entity.dart';

/// The `data` of `gate-scan` /scan and /code, and of `record_plate`.
///
/// All three return `access.scan_answer`:
/// `{scan_id, decision, reason_code, warnings, resolved, scanned_at,
///   pass: {kind, visitor_name, host_unit_name, window: {starts_at, ends_at},
///          …} | null,
///   resident: {name, unit, parking_bays, …} | null, courier}`.
/// A plate adds `owner: {name}`, `unit: {name}` and `parking_bay`; an
/// unknown plate is only `{decision: refused, reason_code: unknown_plate}`.
abstract final class GateScanOutcomeModel {
  static GateScanOutcomeEntity fromJson(Object? data,
      {required String scanId}) {
    final json =
        data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
    final pass = json.readMapOrNull('pass');
    final resident = json.readMapOrNull('resident');
    final owner = json.readMapOrNull('owner');
    final window = pass?.readMapOrNull('window');
    final windowEndsAt = window?.readLocalDateTimeOrNull('ends_at');
    return GateScanOutcomeEntity(
      scanId: json.readStringOrNull('scan_id') ?? scanId,
      decision: GateScanDecision.fromCode(json.readStringOrNull('decision')),
      reasonCode: json.readStringOrNull('reason_code'),
      passKind: pass?.readStringOrNull('kind') ??
          (resident != null || owner != null ? 'resident' : null),
      personName: pass?.readStringOrNull('visitor_name') ??
          resident?.readStringOrNull('name') ??
          owner?.readStringOrNull('name'),
      unitName: pass?.readStringOrNull('host_unit_name') ??
          resident?.readStringOrNull('unit') ??
          json.readMapOrNull('unit')?.readStringOrNull('name'),
      windowStartsAt: window?.readLocalDateTimeOrNull('starts_at'),
      windowEndsAt: windowEndsAt,
      validUntil: windowEndsAt,
      parkingBay: json.readStringOrNull('parking_bay') ??
          _firstOrNull(resident?.readListOfStrings('parking_bays')),
      otherCarsToday: json.readListOfStrings('other_cars_today'),
    );
  }

  static String? _firstOrNull(List<String>? values) =>
      values == null || values.isEmpty ? null : values.first;
}
