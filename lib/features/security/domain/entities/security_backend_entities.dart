import 'package:equatable/equatable.dart';

/// `security_home`: open incidents, today's patrols and the guards whose
/// shift started more than 15 minutes ago without them starting it.
class SecuritySummaryEntity extends Equatable {
  const SecuritySummaryEntity({
    this.openIncidentsCount = 0,
    this.patrolDoneCount = 0,
    this.patrolTotalCount = 0,
    this.lateGuardProfileIds = const [],
  });

  final int openIncidentsCount;

  /// Points scanned and all points, summed over today's patrol runs.
  final int patrolDoneCount;
  final int patrolTotalCount;
  final List<int> lateGuardProfileIds;

  @override
  List<Object?> get props => [
        openIncidentsCount,
        patrolDoneCount,
        patrolTotalCount,
        lateGuardProfileIds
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
  });

  final int profileId;
  final String roleKey;
  final bool isOnBreak;

  @override
  List<Object?> get props => [profileId, roleKey, isOnBreak];
}

/// A handover note (`handovers`), newest first.
class SecurityHandoverRowEntity extends Equatable {
  const SecurityHandoverRowEntity({
    required this.sessionId,
    required this.profileId,
    required this.note,
    this.endedAt,
    this.isUnread = false,
  });

  final String sessionId;
  final int profileId;
  final String note;
  final DateTime? endedAt;
  final bool isUnread;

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
  });

  final String runId;
  final int guardProfileId;
  final String routeKey;
  final int done;
  final int remaining;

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
