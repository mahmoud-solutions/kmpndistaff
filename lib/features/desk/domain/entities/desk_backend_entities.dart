import 'package:equatable/equatable.dart';

/// `desk_home`: parcel counts and the parcel waiting past the alert time.
class DeskHomeSummaryEntity extends Equatable {
  const DeskHomeSummaryEntity({
    this.waitingCount = 0,
    this.onTheWayCount = 0,
    this.deliveredCount = 0,
    this.longestWaitingParcelId,
  });

  final int waitingCount;
  final int onTheWayCount;
  final int deliveredCount;

  /// Set when a parcel waits longer than `parcel_waiting_alert_hours`.
  final String? longestWaitingParcelId;

  @override
  List<Object?> get props =>
      [waitingCount, onTheWayCount, deliveredCount, longestWaitingParcelId];
}

/// The parcel states `parcels_list` filters on.
enum DeskParcelStatus {
  waiting('waiting'),
  onTheWay('on_the_way'),
  delivered('delivered');

  const DeskParcelStatus(this.code);

  final String code;
}

/// A row of `parcels_list`.
class DeskParcelRowEntity extends Equatable {
  const DeskParcelRowEntity({
    required this.id,
    required this.unitId,
    required this.carrier,
    required this.deliveryWay,
    this.waitingFor,
    this.callAttempts = 0,
    this.unitName,
    this.residentName,
    this.residentPhone,
    this.deliveredToName,
    this.status = 'waiting',
  });

  final String id;
  final int unitId;
  final String status;

  bool get isDelivered => status == 'delivered';
  final String? unitName;
  final String? residentName;
  final String? residentPhone;
  final String? deliveredToName;

  /// amazon, aramex, dhl, bosta, noon, other.
  final String carrier;

  /// staff, pickup, courier.
  final String deliveryWay;

  /// How long it has waited since it was received.
  final Duration? waitingFor;
  final int callAttempts;

  @override
  List<Object?> get props => [id, unitId, carrier, deliveryWay, callAttempts];
}

/// A stored found item (`lost_items`), with the lost report it may match.
class DeskFoundItemRowEntity extends Equatable {
  const DeskFoundItemRowEntity({
    required this.id,
    required this.what,
    this.description,
    this.storagePlace,
    this.lostReportId,
    this.reportDescription,
    this.reportUnitId,
    this.foundAtPlace,
    this.foundAt,
    this.reportUnitName,
    this.reporterName,
    this.reporterPhone,
    this.photoPath, //
  });

  final String? foundAtPlace;
  final DateTime? foundAt;
  final String? reportUnitName;
  final String? reporterName;
  final String? reporterPhone;
  final String? photoPath; //

  final String id;
  final String what;
  final String? description;
  final String? storagePlace;
  final String? lostReportId;
  final String? reportDescription;
  final int? reportUnitId;

  bool get hasMatch => lostReportId != null;

  @override
  List<Object?> get props => [id, what, lostReportId];
}

class DeskHouseholdMemberEntity extends Equatable {
  const DeskHouseholdMemberEntity({
    required this.profileId,
    required this.name,
    this.role,
    this.status,
  });

  final int profileId;
  final String name;
  final String? role;
  final String? status;

  @override
  List<Object?> get props => [profileId, name, role, status];
}
