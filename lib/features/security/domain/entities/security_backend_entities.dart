import 'package:equatable/equatable.dart';

import 'security_incident_records.dart';

/// `security_home`: open incidents, today's patrols and the guards whose
/// shift started more than 15 minutes ago without them starting it.
class SecuritySummaryEntity extends Equatable {
  const SecuritySummaryEntity({
    this.openIncidentsCount = 0,
    this.patrolDoneCount = 0,
    this.patrolTotalCount = 0,
    this.lateGuardProfileIds = const [],
    this.recentIncidents = const [],
  });

  final int openIncidentsCount;

  /// Points scanned and all points, summed over today's patrol runs.
  final int patrolDoneCount;
  final int patrolTotalCount;
  final List<int> lateGuardProfileIds;
  final List<SecurityIncidentRowEntity> recentIncidents;

  @override
  List<Object?> get props => [
        openIncidentsCount,
        patrolDoneCount,
        patrolTotalCount,
        lateGuardProfileIds,
        recentIncidents
      ];
}

/// The filters of `guards_now`.
enum SecurityGuardsFilter {
  all('all'),
  onGates('on gates'),
  onPatrol('on patrol'),
  onBreak('on break');

  const SecurityGuardsFilter(this.code);

  final String code;
}

/// A guard on shift now (`guards_now`): ids only, no name yet.
class SecurityGuardNowEntity extends Equatable {
  const SecurityGuardNowEntity({
    required this.profileId,
    required this.roleKey,
    this.isOnBreak = false,
    this.name,
    this.postName,
    this.startsAt,
    this.isLate = false,
    this.phone,
  });

  final int profileId;
  final String roleKey;
  final bool isOnBreak;
  final String? name;
  final String? postName;
  final DateTime? startsAt;
  final bool isLate;
  final String? phone;

  @override
  List<Object?> get props =>
      [profileId, roleKey, isOnBreak, name, postName, startsAt, isLate, phone];
}

/// A handover note (`handovers`), newest first.
class SecurityHandoverRowEntity extends Equatable {
  const SecurityHandoverRowEntity({
    required this.sessionId,
    required this.profileId,
    required this.note,
    this.endedAt,
    this.isUnread = false,
    this.fromName,
    this.toName,
    this.postName,
  });

  final String sessionId;
  final int profileId;
  final String note;
  final DateTime? endedAt;
  final bool isUnread;
  final String? fromName;
  final String? toName;
  final String? postName;

  @override
  List<Object?> get props => [sessionId, isUnread];
}

class SecurityPatrolRunEntity extends Equatable {
  const SecurityPatrolRunEntity({
    required this.runId,
    required this.guardProfileId,
    required this.routeKey,
    this.done = 0,
    this.remaining = 0,
    this.guardName,
    this.startedAt,
    this.endedAt,
  });

  final String runId;
  final int guardProfileId;
  final String routeKey;
  final int done;
  final int remaining;
  final String? guardName;
  final DateTime? startedAt;
  final DateTime? endedAt;

  int get total => done + remaining;
  bool get isCompleted => remaining == 0 && total > 0;

  @override
  List<Object?> get props => [runId, guardProfileId, routeKey, done, remaining];
}

class SecurityPatrolDetailEntity extends Equatable {
  const SecurityPatrolDetailEntity({
    required this.runId,
    this.done = 0,
    this.total = 0,
    this.nextPointName,
    this.nextPointCheck,
  });

  final String runId;
  final int done;
  final int total;
  final String? nextPointName;
  final String? nextPointCheck;

  @override
  List<Object?> get props =>
      [runId, done, total, nextPointName, nextPointCheck];
}

class SecurityReportedIncidentEntity extends Equatable {
  const SecurityReportedIncidentEntity({
    required this.incidentId,
    this.similarOpenIncidentId,
  });

  final int incidentId;
  final int? similarOpenIncidentId;

  @override
  List<Object?> get props => [incidentId, similarOpenIncidentId];
}
