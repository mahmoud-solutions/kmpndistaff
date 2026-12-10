import 'package:equatable/equatable.dart';

/// Answer of `request_walkin`: the request id and the host's phone so the
/// officer can call.
class GateWalkinRequestEntity extends Equatable {
  const GateWalkinRequestEntity({required this.requestId, this.hostPhone});

  final String requestId;
  final String? hostPhone;

  @override
  List<Object?> get props => [requestId, hostPhone];
}

/// The states of a walk-in request.
enum GateWalkinStatus {
  sent,
  approved,
  refused,
  timedOut,
  cancelled,
  admitted;

  static GateWalkinStatus fromCode(String? value) => switch (value) {
        'approved' => approved,
        'refused' || 'rejected' || 'declined' => refused,
        'timed_out' || 'expired' => timedOut,
        'cancelled' || 'canceled' => cancelled,
        'admitted' || 'entered' => admitted,
        _ => sent,
      };

  bool get isWaiting => this == sent;
}

/// A row of `pending_walkins`.
class GatePendingWalkinEntity extends Equatable {
  const GatePendingWalkinEntity({
    required this.requestId,
    required this.visitorName,
    required this.status,
    this.unitId,
    this.unitName,
    this.hostProfileId,
    this.createdAt,
    this.expiresAt,
    this.secondsLeft = 0,
    this.deliveredAt,
    this.seenAt,
  });

  final String requestId;
  final String visitorName;
  final GateWalkinStatus status;
  final int? unitId;
  final String? unitName;
  final int? hostProfileId;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final int secondsLeft;
  final DateTime? deliveredAt;
  final DateTime? seenAt;

  @override
  List<Object?> get props =>
      [requestId, visitorName, status, secondsLeft, deliveredAt, seenAt];
}

/// A row of `recent_plates`.
class GateRecentPlateEntity extends Equatable {
  const GateRecentPlateEntity({
    required this.letters,
    required this.digits,
    this.unitName,
    this.decision,
    this.lastScannedAt,
  });

  final String letters;
  final String digits;
  final String? unitName;
  final String? decision;
  final DateTime? lastScannedAt;

  @override
  List<Object?> get props => [letters, digits, lastScannedAt];
}

/// `active_emergency_info`: the compound emergency, if any.
class GateEmergencyEntity extends Equatable {
  const GateEmergencyEntity({
    this.emergencyId,
    this.kind,
    this.place,
    this.declaredAt,
    this.declaredByName,
  });

  final String? emergencyId;

  /// fire, gas, security_threat, other.
  final String? kind;
  final String? place;
  final DateTime? declaredAt;
  final String? declaredByName;

  @override
  List<Object?> get props => [emergencyId, kind, place, declaredAt];
}
