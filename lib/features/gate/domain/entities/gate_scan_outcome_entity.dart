import 'package:equatable/equatable.dart';

import 'gate_scan_decision.dart';

/// The answer to a scan (`gate-scan` /scan, /code or /plate). The scan id
/// is the one the app made; admit or refuse use it within 10 minutes.
class GateScanOutcomeEntity extends Equatable {
  const GateScanOutcomeEntity({
    required this.scanId,
    required this.decision,
    this.reasonCode,
    this.passKind,
    this.personName,
    this.unitName,
    this.hostName,
    this.windowStartsAt,
    this.windowEndsAt,
    this.validUntil,
    this.parkingBay,
    this.otherCarsToday = const [],
    this.workDays,
    this.workHours,
    this.emergencyKind,
    this.emergencyDeclaredAt,
    this.emergencyDeclaredBy,
  });

  final String scanId;
  final GateScanDecision decision;

  /// Why it was refused, e.g. `expired`, `used`, `not_started`,
  /// `services_restricted`, `compound_lockdown`, `unknown_plate`.
  final String? reasonCode;

  /// guest, worker, delivery, visitor_vehicle, ride, truck, resident…
  final String? passKind;
  final String? personName;
  final String? unitName;
  final String? hostName;
  final DateTime? windowStartsAt;
  final DateTime? windowEndsAt;
  final DateTime? validUntil;
  final String? parkingBay;
  final List<String> otherCarsToday;
  final String? workDays;
  final String? workHours;
  final String? emergencyKind;
  final DateTime? emergencyDeclaredAt;
  final String? emergencyDeclaredBy;

  bool get isLockdown => reasonCode == 'compound_lockdown';
  bool get isWorker => passKind == 'worker';

  @override
  List<Object?> get props => [
        scanId,
        decision,
        reasonCode,
        passKind,
        personName,
        unitName,
        hostName,
        windowStartsAt,
        windowEndsAt,
        validUntil,
        parkingBay,
        otherCarsToday,
        workDays,
        workHours,
        emergencyKind,
        emergencyDeclaredAt,
        emergencyDeclaredBy,
      ];
}
