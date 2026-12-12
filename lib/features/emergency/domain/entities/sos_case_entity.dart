import 'package:equatable/equatable.dart';

/// The steps of a medical SOS case.
enum SosCaseStatus {
  raised,
  onTheWay,
  arrived,
  ended;

  static SosCaseStatus fromCode(String? value) => switch (value) {
        'on_the_way' => onTheWay,
        'arrived' => arrived,
        'ended' || 'closed' => ended,
        _ => raised,
      };
}

/// A row of `emergency_cases`.
class SosCaseEntity extends Equatable {
  const SosCaseEntity({
    required this.id,
    required this.status,
    required this.version,
    this.unitName,
    this.raisedByName,
    this.raisedByPhone,
    this.nearestGateId,
    this.nearestGateName,
    this.outcome,
    this.note,
    this.raisedAt,
    this.gateOpenRequestedAt,
    this.gateOpenedAt,
    this.endedAt,
    this.durationSeconds,
  });

  final String id;
  final SosCaseStatus status;

  /// Sent back with every step (optimistic locking).
  final int version;
  final String? unitName;
  final String? raisedByName;
  final String? raisedByPhone;
  final int? nearestGateId;
  final String? nearestGateName;

  /// handled_on_site, transferred_to_hospital or false_alarm.
  final String? outcome;
  final String? note;
  final DateTime? raisedAt;
  final DateTime? gateOpenRequestedAt;
  final DateTime? gateOpenedAt;
  final DateTime? endedAt;
  final int? durationSeconds;

  @override
  List<Object?> get props => [id, status, version, endedAt];
}

/// `active_emergency_info` with the declaring id, and `emergency_status`.
class CompoundEmergencyEntity extends Equatable {
  const CompoundEmergencyEntity({
    this.emergencyId,
    this.kind,
    this.place,
    this.declaredAt,
    this.declaredByName,
    this.acknowledgedGates = 0,
    this.totalGates = 0,
    this.missingGateNames = const [],
    this.missingOfficerName,
    this.missingOfficerPhone,
  });

  final String? emergencyId;
  final String? kind;
  final String? place;
  final DateTime? declaredAt;
  final String? declaredByName;
  final int acknowledgedGates;
  final int totalGates;
  final List<String> missingGateNames;
  final String? missingOfficerName;
  final String? missingOfficerPhone;

  @override
  List<Object?> get props =>
      [emergencyId, kind, place, declaredAt, acknowledgedGates, totalGates];
}
