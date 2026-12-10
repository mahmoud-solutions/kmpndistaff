import 'package:equatable/equatable.dart';

class GateExpectedCourierEntity extends Equatable {
  const GateExpectedCourierEntity({
    required this.courierId,
    required this.courierName,
    this.photoPath,
    this.shopId,
    this.shopName,
    this.deliveriesCount = 0,
    this.windowEndsAt,
  });

  final String courierId;
  final String courierName;
  final String? photoPath;
  final String? shopId;
  final String? shopName;
  final int deliveriesCount;
  final DateTime? windowEndsAt;

  @override
  List<Object?> get props => [
        courierId,
        courierName,
        photoPath,
        shopId,
        shopName,
        deliveriesCount,
        windowEndsAt,
      ];
}

class GateCourierExitResultEntity extends Equatable {
  const GateCourierExitResultEntity({
    required this.gateEventId,
    required this.courierId,
    this.closedPermits = 0,
    this.openPermits = 0,
    this.duplicate = false,
  });

  final String gateEventId;
  final String courierId;
  final int closedPermits;
  final int openPermits;
  final bool duplicate;

  @override
  List<Object?> get props => [
        gateEventId,
        courierId,
        closedPermits,
        openPermits,
        duplicate,
      ];
}
