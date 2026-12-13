import 'package:equatable/equatable.dart';

class SecurityIncidentRowEntity extends Equatable {
  const SecurityIncidentRowEntity({
    required this.id,
    required this.typeCode,
    required this.place,
    required this.status,
    this.priority = 'normal',
    this.createdAt,
    this.reporterName,
    this.plate,
    this.photoCount = 0,
  });

  final int id;
  final String typeCode;
  final String place;
  final String status;
  final String priority;
  final DateTime? createdAt;
  final String? reporterName;
  final String? plate;
  final int photoCount;

  bool get isUrgent => priority == 'urgent';

  @override
  List<Object?> get props =>
      [id, typeCode, place, status, priority, createdAt, reporterName, plate];
}

class SecurityIncidentsPageEntity extends Equatable {
  const SecurityIncidentsPageEntity({
    this.openCount = 0,
    this.closedCount = 0,
    this.items = const [],
  });

  final int openCount;
  final int closedCount;
  final List<SecurityIncidentRowEntity> items;

  @override
  List<Object?> get props => [openCount, closedCount, items];
}

class SecurityIncidentDetailEntity extends Equatable {
  const SecurityIncidentDetailEntity({
    required this.id,
    required this.typeCode,
    required this.place,
    required this.status,
    this.description,
    this.createdAt,
    this.reporterName,
    this.reporterPhone,
    this.plate,
    this.gateName,
    this.patrolPointName,
    this.photoPaths = const [],
    this.outcomeCode,
    this.resolutionNotes,
    this.cameraId,
    this.latitude,
    this.longitude,
  });

  final int id;
  final String typeCode;
  final String place;
  final String status;
  final String? description;
  final DateTime? createdAt;
  final String? reporterName;
  final String? reporterPhone;
  final String? plate;
  final String? gateName;
  final String? patrolPointName;
  final List<String> photoPaths;
  final String? outcomeCode;
  final String? resolutionNotes;
  final String? cameraId;
  final double? latitude;
  final double? longitude;

  bool get hasCoordinates => latitude != null && longitude != null;

  bool get isOpen =>
      status == 'open' || status == 'in_progress' || status == 'under_review';

  @override
  List<Object?> get props => [id, status, outcomeCode];
}

class SecurityCameraRowEntity extends Equatable {
  const SecurityCameraRowEntity({
    required this.id,
    required this.name,
    required this.area,
    required this.status,
    this.lastSeenAt,
  });

  final String id;
  final String name;
  final String area;
  final String status;
  final DateTime? lastSeenAt;

  bool get isOnline => status == 'online';

  @override
  List<Object?> get props => [id, name, area, status, lastSeenAt];
}

enum SecurityReportRange {
  today('today'),
  week('week'),
  month('month');

  const SecurityReportRange(this.code);

  final String code;
}

class SecurityReportEntity extends Equatable {
  const SecurityReportEntity({
    this.entriesTotal = 0,
    this.refusalsTotal = 0,
    this.entriesByHour = const [],
    this.incidentsTotal = 0,
    this.incidentsClosed = 0,
    this.patrolsTotal = 0,
    this.patrolsCompleted = 0,
    this.shiftsTotal = 0,
    this.shiftsStarted = 0,
  });

  final int entriesTotal;
  final int refusalsTotal;
  final List<int> entriesByHour;
  final int incidentsTotal;
  final int incidentsClosed;
  final int patrolsTotal;
  final int patrolsCompleted;
  final int shiftsTotal;
  final int shiftsStarted;

  @override
  List<Object?> get props => [
        entriesTotal,
        refusalsTotal,
        entriesByHour,
        incidentsTotal,
        incidentsClosed,
        patrolsTotal,
        patrolsCompleted,
        shiftsTotal,
        shiftsStarted,
      ];
}
