import 'package:equatable/equatable.dart';

/// `planner_home`: running and waiting orders, and the orders that need the
/// planner's decision.
class PlannerSummaryEntity extends Equatable {
  const PlannerSummaryEntity({
    this.inProgressCount = 0,
    this.waitingForPartCount = 0,
    this.decisionOrderIds = const [],
  });

  final int inProgressCount;
  final int waitingForPartCount;
  final List<String> decisionOrderIds;

  @override
  List<Object?> get props =>
      [inProgressCount, waitingForPartCount, decisionOrderIds];
}

/// The filters of `planner_tasks`.
enum PlannerTasksFilter {
  inProgress('in_progress'),
  waitingForPart('waiting_for_part'),
  notSolved('not_solved'),
  noTechnician('no_technician'),
  done('done');

  const PlannerTasksFilter(this.code);

  final String code;
}

/// A row of `planner_tasks`.
class PlannerTaskRowEntity extends Equatable {
  const PlannerTaskRowEntity({
    required this.id,
    required this.status,
    this.place,
    this.technicianProfileId,
    this.trade,
    this.title,
    this.unitName,
    this.technicianName,
    this.isUrgent = false,
    this.dueAt,
  });

  final String id;
  final String status;
  final String? place;
  final int? technicianProfileId;
  final String? trade;
  final String? title;
  final String? unitName;
  final String? technicianName;
  final bool isUrgent;
  final DateTime? dueAt;

  @override
  List<Object?> get props => [id, status, technicianProfileId, title];
}

class PlannerDueRowEntity extends Equatable {
  const PlannerDueRowEntity({
    required this.id,
    required this.minutesLeft,
    this.title,
    this.trade,
    this.place,
    this.unitName,
    this.technicianName,
    this.isUrgent = false,
  });

  final String id;
  final int minutesLeft;
  final String? title;
  final String? trade;
  final String? place;
  final String? unitName;
  final String? technicianName;
  final bool isUrgent;

  @override
  List<Object?> get props => [id, minutesLeft];
}

/// A technician on shift (`technicians_on_shift`) with the name from
/// `planner_staff`.
class PlannerTechnicianRowEntity extends Equatable {
  const PlannerTechnicianRowEntity({
    required this.profileId,
    required this.openTasks,
    required this.status,
    this.name,
    this.trade,
  });

  final int profileId;
  final int openTasks;

  /// available, break or outside.
  final String status;
  final String? name;
  final String? trade;

  @override
  List<Object?> get props => [profileId, openTasks, status, name];
}

/// A recurring task (`recurring_tasks_list`).
class PlannerRecurringTaskEntity extends Equatable {
  const PlannerRecurringTaskEntity({
    required this.id,
    required this.isActive,
    this.trade,
    this.place,
    this.description,
    this.frequency,
    this.nextRunAt,
  });

  final String id;
  final bool isActive;
  final String? trade;
  final String? place;
  final String? description;

  /// daily, weekly or monthly.
  final String? frequency;
  final DateTime? nextRunAt;

  @override
  List<Object?> get props => [id, isActive, nextRunAt];
}

class PlannerTaskDetailEntity extends Equatable {
  const PlannerTaskDetailEntity({
    required this.id,
    required this.status,
    required this.version,
    this.trade,
    this.place,
    this.unitName,
    this.title,
    this.description,
    this.visitWindow,
    this.note,
    this.createdAt,
    this.startedAt,
    this.dueAt,
    this.technicianProfileId,
    this.technicianName,
    this.technicianPhone,
    this.technicianTrade,
    this.technicianStatus,
    this.preferredDate,
    this.preferredWindow,
    this.photoPaths = const [],
  });

  final String id;
  final String status;
  final int version;
  final DateTime? preferredDate;
  final String? preferredWindow;
  final List<String> photoPaths;

  bool get canAssign =>
      status == 'new' ||
      status == 'no_technician' ||
      status == 'not_solved' ||
      status == 'reopened';

  bool get canSchedule =>
      status != 'done' && status != 'cancelled' && status != 'closed';
  final String? trade;
  final String? place;
  final String? unitName;
  final String? title;
  final String? description;
  final String? visitWindow;
  final String? note;
  final DateTime? createdAt;
  final DateTime? startedAt;
  final DateTime? dueAt;
  final int? technicianProfileId;
  final String? technicianName;
  final String? technicianPhone;
  final String? technicianTrade;
  final String? technicianStatus;

  @override
  List<Object?> get props => [
        id,
        status,
        version,
        trade,
        place,
        technicianProfileId,
        technicianName,
      ];
}

class PlannerAssignableTechnicianEntity extends Equatable {
  const PlannerAssignableTechnicianEntity({
    required this.profileId,
    required this.name,
    this.phone,
    this.trade,
    this.openTasks = 0,
    this.isOnShift = false,
  });

  final int profileId;
  final String name;
  final String? phone;
  final String? trade;
  final int openTasks;
  final bool isOnShift;

  @override
  List<Object?> get props => [profileId, name, phone, trade, openTasks, isOnShift];
}
