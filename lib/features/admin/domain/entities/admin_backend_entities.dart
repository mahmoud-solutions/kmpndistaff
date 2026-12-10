import 'package:equatable/equatable.dart';

class AdminOverviewDecisionEntity extends Equatable {
  const AdminOverviewDecisionEntity({
    required this.id,
    required this.kind,
    required this.title,
    required this.line,
  });

  final String id;
  final String kind;
  final String title;
  final String line;

  @override
  List<Object?> get props => [id, kind, title, line];
}

class AdminOverviewEntity extends Equatable {
  const AdminOverviewEntity({
    this.today,
    this.entriesToday = 0,
    this.openTasks = 0,
    this.openIncidents = 0,
    this.guardsOnDuty = 0,
    this.collectionPercent = 0,
    this.needsDecision = const [],
  });

  final String? today;
  final int entriesToday;
  final int openTasks;
  final int openIncidents;
  final int guardsOnDuty;
  final int collectionPercent;
  final List<AdminOverviewDecisionEntity> needsDecision;

  @override
  List<Object?> get props => [
        today,
        entriesToday,
        openTasks,
        openIncidents,
        guardsOnDuty,
        collectionPercent,
        needsDecision,
      ];
}

class AdminRoleInfoEntity extends Equatable {
  const AdminRoleInfoEntity({
    required this.key,
    required this.titleAr,
    required this.titleEn,
    this.groupKey,
    this.requiresShiftStart = false,
    this.staffCount = 0,
    this.permissionCodes = const [],
  });

  final String key;
  final String? groupKey;
  final String titleAr;
  final String titleEn;
  final bool requiresShiftStart;
  final int staffCount;
  final List<String> permissionCodes;

  @override
  List<Object?> get props => [key, staffCount, permissionCodes];
}

class AdminPermissionInfoEntity extends Equatable {
  const AdminPermissionInfoEntity({
    required this.code,
    required this.titleAr,
    required this.titleEn,
    this.description,
  });

  final String code;
  final String titleAr;
  final String titleEn;
  final String? description;

  @override
  List<Object?> get props => [code, titleAr, titleEn];
}

class AdminRolesDirectoryEntity extends Equatable {
  const AdminRolesDirectoryEntity({
    this.roles = const [],
    this.permissions = const [],
  });

  final List<AdminRoleInfoEntity> roles;
  final List<AdminPermissionInfoEntity> permissions;

  @override
  List<Object?> get props => [roles, permissions];
}

class AdminFeeRateEntity extends Equatable {
  const AdminFeeRateEntity({
    required this.id,
    required this.billType,
    required this.period,
    required this.amountPiastres,
    this.unitType,
    this.perSqm = false,
    this.payer,
  });

  final String id;
  final String billType;
  final String period;
  final String? unitType;
  final int amountPiastres;
  final bool perSqm;
  final String? payer;

  @override
  List<Object?> get props => [id, billType, period, amountPiastres];
}

class AdminSettingsEntity extends Equatable {
  const AdminSettingsEntity({
    this.bookingHorizonDays = 0,
    this.bookingsPerUnitWeek = 0,
    this.bookingReminderMinutes = 0,
    this.bookingCheckinGraceMinutes = 0,
    this.cancellationFreeWindowHours = 0,
    this.allowRefundExceptionAfterWindow = false,
    this.feeRates = const [],
  });

  final int bookingHorizonDays;
  final int bookingsPerUnitWeek;
  final int bookingReminderMinutes;
  final int bookingCheckinGraceMinutes;
  final int cancellationFreeWindowHours;
  final bool allowRefundExceptionAfterWindow;
  final List<AdminFeeRateEntity> feeRates;

  @override
  List<Object?> get props => [
        bookingHorizonDays,
        bookingsPerUnitWeek,
        cancellationFreeWindowHours,
        allowRefundExceptionAfterWindow,
        feeRates,
      ];
}

class AdminShiftSlotEntity extends Equatable {
  const AdminShiftSlotEntity({
    required this.scheduleId,
    required this.period,
    this.staffMemberId,
    this.profileId,
    this.nameAr,
    this.nameEn,
    this.status,
    this.isStandby = false,
  });

  final String scheduleId;
  final String period;
  final String? staffMemberId;
  final int? profileId;
  final String? nameAr;
  final String? nameEn;
  final String? status;
  final bool isStandby;

  @override
  List<Object?> get props => [scheduleId, period, staffMemberId, status];
}

class AdminShiftPostEntity extends Equatable {
  const AdminShiftPostEntity({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    this.gateId,
    this.shifts = const [],
  });

  final int id;
  final String nameAr;
  final String nameEn;
  final int? gateId;
  final List<AdminShiftSlotEntity> shifts;

  @override
  List<Object?> get props => [id, nameAr, nameEn, shifts];
}

class AdminUnguardedShiftEntity extends Equatable {
  const AdminUnguardedShiftEntity({
    required this.postId,
    required this.period,
    required this.scheduleId,
  });

  final int postId;
  final String period;
  final String scheduleId;

  @override
  List<Object?> get props => [postId, period, scheduleId];
}

class AdminShiftBoardEntity extends Equatable {
  const AdminShiftBoardEntity({
    required this.date,
    this.periods = const [],
    this.posts = const [],
    this.unguarded = const [],
  });

  final String date;
  final List<String> periods;
  final List<AdminShiftPostEntity> posts;
  final List<AdminUnguardedShiftEntity> unguarded;

  @override
  List<Object?> get props => [date, periods, posts, unguarded];
}

class AdminCoverCandidateEntity extends Equatable {
  const AdminCoverCandidateEntity({
    required this.staffMemberId,
    required this.profileId,
    required this.isStandby,
    this.name,
  });

  final String staffMemberId;
  final int profileId;
  final bool isStandby;
  final String? name;

  @override
  List<Object?> get props => [staffMemberId, profileId, isStandby, name];
}

class AdminAttendanceRowEntity extends Equatable {
  const AdminAttendanceRowEntity({
    required this.staffMemberId,
    required this.profileId,
    required this.state,
    this.name,
    this.expectedAt,
    this.startedAt,
  });

  final String staffMemberId;
  final int profileId;
  final String? name;
  final DateTime? expectedAt;
  final DateTime? startedAt;
  final String state;

  @override
  List<Object?> get props => [staffMemberId, profileId, state, startedAt];
}

class AdminAuditEntryEntity extends Equatable {
  const AdminAuditEntryEntity({
    required this.id,
    required this.section,
    required this.action,
    this.subjectType,
    this.subjectId,
    this.createdAt,
    this.actorProfileId,
    this.actorName,
    this.actorNameEn,
    this.subjectName,
    this.subjectNameEn,
  });

  final String id;
  final String section;
  final String action;
  final String? subjectType;
  final String? subjectId;
  final DateTime? createdAt;
  final int? actorProfileId;
  final String? actorName;
  final String? actorNameEn;
  final String? subjectName;
  final String? subjectNameEn;

  @override
  List<Object?> get props => [id, section, action, createdAt];
}

class AdminStaffShiftItemEntity extends Equatable {
  const AdminStaffShiftItemEntity({
    required this.workDate,
    required this.period,
    this.roleKey,
    this.isStandby = false,
  });

  final String workDate;
  final String period;
  final String? roleKey;
  final bool isStandby;

  @override
  List<Object?> get props => [workDate, period, roleKey, isStandby];
}

class AdminStaffProfileEntity extends Equatable {
  const AdminStaffProfileEntity({
    required this.staffMemberId,
    required this.name,
    required this.roles,
    this.profileId,
    this.status,
    this.trade,
    this.postArabic,
    this.postEnglish,
    this.maskedNationalId,
    this.phone,
    this.shiftsThisWeek = const [],
  });

  final String staffMemberId;
  final int? profileId;
  final String? status;
  final String? trade;
  final String? postArabic;
  final String? postEnglish;
  final String name;
  final List<String> roles;
  final String? maskedNationalId;
  final String? phone;
  final List<AdminStaffShiftItemEntity> shiftsThisWeek;

  @override
  List<Object?> get props => [staffMemberId, status, roles, name];
}
