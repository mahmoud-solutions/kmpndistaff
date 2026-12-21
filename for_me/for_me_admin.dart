import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/helpers/load_all.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/presentation/selection_cubit.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/roles/staff_role.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_backend_action.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_data.dart';
import 'package:kmpndi_staff/core/widgets/app_dark_info_card.dart';
import 'package:kmpndi_staff/core/widgets/app_document_row.dart';
import 'package:kmpndi_staff/core/widgets/app_fact_data.dart';
import 'package:kmpndi_staff/core/widgets/app_fact_list.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_info_list.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_person_hero_card.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_segmented_control.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_selection_card_list.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_toggle_row.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_summary_card.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';

/// Everything the Admin feature needs, created on first use.
void registerAdminFeature() {
  serviceLocator
    ..registerLazySingleton<AdminRemoteDataSource>(
      () => AdminRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<AdminRepository>(
      () => AdminRepositoryImpl(serviceLocator<AdminRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetStaffDirectory(serviceLocator<AdminRepository>()))
    ..registerLazySingleton(
        () => GetAdminOverview(serviceLocator<AdminRepository>()))
    ..registerLazySingleton(
        () => GetAdminRoles(serviceLocator<AdminRepository>()))
    ..registerLazySingleton(
        () => GetAdminSettings(serviceLocator<AdminRepository>()))
    ..registerLazySingleton(
        () => GetAdminShiftBoard(serviceLocator<AdminRepository>()))
    ..registerLazySingleton(
        () => ScheduleAdminShift(serviceLocator<AdminRepository>()))
    ..registerLazySingleton(
        () => GetAdminCoverCandidates(serviceLocator<AdminRepository>()))
    ..registerLazySingleton(
        () => AssignAdminCover(serviceLocator<AdminRepository>()))
    ..registerLazySingleton(
        () => GetAdminAttendance(serviceLocator<AdminRepository>()))
    ..registerLazySingleton(
        () => GetAdminAuditLog(serviceLocator<AdminRepository>()))
    ..registerLazySingleton(
        () => GetAdminStaffProfile(serviceLocator<AdminRepository>()))
    ..registerLazySingleton(
        () => UpdateAdminStaffMember(serviceLocator<AdminRepository>()))
    ..registerLazySingleton(
        () => SetAdminStaffStatus(serviceLocator<AdminRepository>()));
}

class AdminAttendanceEntity {
  const AdminAttendanceEntity({
    required this.id,
    required this.letter,
    required this.name,
    required this.line,
    required this.isLate,
  });

  final String id;
  final String letter;
  final String name;
  final String line;
  final bool isLate;
}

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

class AdminDecisionEntity {
  const AdminDecisionEntity({
    required this.id,
    required this.kind,
    required this.icon,
    required this.title,
    required this.line,
  });

  final String id;
  final AdminDecisionKind kind;
  final IconData icon;
  final String title;
  final String line;
}

enum AdminDecisionKind { absence, uncoveredShift }

class AdminGateShiftsEntity {
  const AdminGateShiftsEntity({
    required this.id,
    required this.gateName,
    required this.morning,
    required this.evening,
    this.night,
  });

  final String id;
  final String gateName;
  final String morning;
  final String evening;
  final String? night;
}

class AdminLogEntryEntity {
  const AdminLogEntryEntity(
      {required this.icon,
      required this.sentence,
      required this.area,
      required this.time});

  final IconData icon;
  final String sentence;
  final String area;
  final String time;
}

class AdminRoleEntity {
  const AdminRoleEntity(
      {required this.id,
      required this.icon,
      required this.name,
      required this.people});

  final String id;
  final IconData icon;
  final String name;
  final String people;
}

class AdminSettingEntity {
  const AdminSettingEntity(
      {required this.kind,
      required this.icon,
      required this.title,
      required this.line});

  final AdminSettingKind kind;
  final IconData icon;
  final String title;
  final String line;
}

enum AdminSettingKind {
  gates,
  facilities,
  fees,
  policy,
  visitorRules,
  subscription
}

class AdminStaffMemberEntity {
  const AdminStaffMemberEntity({
    required this.id,
    required this.letter,
    required this.name,
    required this.role,
    required this.isOnShift,
  });

  final String id;
  final String letter;
  final String name;
  final String role;
  final bool isOnShift;
}

/// A row of `staff_list`.
class StaffDirectoryEntity extends Equatable {
  const StaffDirectoryEntity({
    required this.staffMemberId,
    required this.name,
    required this.roles,
    this.profileId,
    this.status,
    this.postArabic,
    this.postEnglish,
    this.isOnDuty = false,
  });

  final String staffMemberId;
  final int? profileId;
  final String name;

  /// Role keys such as gate or tech.
  final List<String> roles;

  /// invited, active, suspended…
  final String? status;
  final String? postArabic;
  final String? postEnglish;
  final bool isOnDuty;

  @override
  List<Object?> get props => [staffMemberId, status, isOnDuty, roles];
}

abstract interface class AdminRepository {
  /// staff_list: all, security, maintenance or offices.
  ResultFuture<List<StaffDirectoryEntity>> getStaff(
      {required int compoundId, String? group});

  /// admin_overview.
  ResultFuture<AdminOverviewEntity> getOverview(int compoundId);

  /// admin_roles.
  ResultFuture<AdminRolesDirectoryEntity> getRoles(int compoundId);

  /// admin_settings.
  ResultFuture<AdminSettingsEntity> getSettings(int compoundId);

  /// admin_shift_board and unguarded_shifts.
  ResultFuture<AdminShiftBoardEntity> getShiftBoard(
      {required int compoundId, required String date});

  /// schedule_shift.
  ResultVoid scheduleShift(
      {required String staffMemberId,
      required String roleKey,
      int? postId,
      required String workDate,
      required String period,
      required bool isStandby});

  /// cover_candidates joined with staff_list.
  ResultFuture<List<AdminCoverCandidateEntity>> getCoverCandidates(
      {required int compoundId, required String scheduleId});

  /// assign_cover.
  ResultVoid assignCover(
      {required String scheduleId, required String staffMemberId});

  /// attendance joined with staff_list.
  ResultFuture<List<AdminAttendanceRowEntity>> getAttendance(
      {required int compoundId, required String date});

  /// audit_log.
  ResultFuture<List<AdminAuditEntryEntity>> getAuditLog(
      {required int compoundId,
      String? section,
      String? from,
      String? to,
      String? before,
      required int limit});

  /// staff_profile.
  ResultFuture<AdminStaffProfileEntity> getStaffProfile(String staffMemberId);

  /// update_staff_member.
  ResultVoid updateStaffMember(
      {required String staffMemberId,
      required List<String> roleKeys,
      String? trade,
      int? postId,
      String? postEn,
      String? postAr});

  /// set_staff_status.
  ResultVoid setStaffStatus(
      {required String staffMemberId, required String status});
}

class AssignAdminCoverParams extends Equatable {
  const AssignAdminCoverParams({
    required this.scheduleId,
    required this.staffMemberId,
  });

  final String scheduleId;
  final String staffMemberId;

  @override
  List<Object?> get props => [scheduleId, staffMemberId];
}

/// assign_cover.
class AssignAdminCover extends UseCase<void, AssignAdminCoverParams> {
  const AssignAdminCover(this._repository);

  final AdminRepository _repository;

  @override
  ResultVoid call(AssignAdminCoverParams params) => _repository.assignCover(
      scheduleId: params.scheduleId, staffMemberId: params.staffMemberId);
}

class GetAdminAttendanceParams extends Equatable {
  const GetAdminAttendanceParams({
    required this.compoundId,
    required this.date,
  });

  final int compoundId;
  final String date;

  @override
  List<Object?> get props => [compoundId, date];
}

/// attendance joined with staff_list.
class GetAdminAttendance
    extends UseCase<List<AdminAttendanceRowEntity>, GetAdminAttendanceParams> {
  const GetAdminAttendance(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<List<AdminAttendanceRowEntity>> call(
          GetAdminAttendanceParams params) =>
      _repository.getAttendance(
          compoundId: params.compoundId, date: params.date);
}

class GetAdminAuditLogParams extends Equatable {
  const GetAdminAuditLogParams({
    required this.compoundId,
    this.section,
    this.from,
    this.to,
    this.before,
    required this.limit,
  });

  final int compoundId;
  final String? section;
  final String? from;
  final String? to;
  final String? before;
  final int limit;

  @override
  List<Object?> get props => [compoundId, section, from, to, before, limit];
}

/// audit_log.
class GetAdminAuditLog
    extends UseCase<List<AdminAuditEntryEntity>, GetAdminAuditLogParams> {
  const GetAdminAuditLog(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<List<AdminAuditEntryEntity>> call(
          GetAdminAuditLogParams params) =>
      _repository.getAuditLog(
          compoundId: params.compoundId,
          section: params.section,
          from: params.from,
          to: params.to,
          before: params.before,
          limit: params.limit);
}

class GetAdminCoverCandidatesParams extends Equatable {
  const GetAdminCoverCandidatesParams({
    required this.compoundId,
    required this.scheduleId,
  });

  final int compoundId;
  final String scheduleId;

  @override
  List<Object?> get props => [compoundId, scheduleId];
}

/// cover_candidates joined with staff_list.
class GetAdminCoverCandidates extends UseCase<List<AdminCoverCandidateEntity>,
    GetAdminCoverCandidatesParams> {
  const GetAdminCoverCandidates(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<List<AdminCoverCandidateEntity>> call(
          GetAdminCoverCandidatesParams params) =>
      _repository.getCoverCandidates(
          compoundId: params.compoundId, scheduleId: params.scheduleId);
}

/// admin_overview.
class GetAdminOverview extends UseCase<AdminOverviewEntity, int> {
  const GetAdminOverview(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<AdminOverviewEntity> call(int params) =>
      _repository.getOverview(params);
}

/// admin_roles.
class GetAdminRoles extends UseCase<AdminRolesDirectoryEntity, int> {
  const GetAdminRoles(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<AdminRolesDirectoryEntity> call(int params) =>
      _repository.getRoles(params);
}

/// admin_settings.
class GetAdminSettings extends UseCase<AdminSettingsEntity, int> {
  const GetAdminSettings(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<AdminSettingsEntity> call(int params) =>
      _repository.getSettings(params);
}

class GetAdminShiftBoardParams extends Equatable {
  const GetAdminShiftBoardParams({
    required this.compoundId,
    required this.date,
  });

  final int compoundId;
  final String date;

  @override
  List<Object?> get props => [compoundId, date];
}

/// admin_shift_board and unguarded_shifts.
class GetAdminShiftBoard
    extends UseCase<AdminShiftBoardEntity, GetAdminShiftBoardParams> {
  const GetAdminShiftBoard(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<AdminShiftBoardEntity> call(GetAdminShiftBoardParams params) =>
      _repository.getShiftBoard(
          compoundId: params.compoundId, date: params.date);
}

/// staff_profile.
class GetAdminStaffProfile extends UseCase<AdminStaffProfileEntity, String> {
  const GetAdminStaffProfile(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<AdminStaffProfileEntity> call(String params) =>
      _repository.getStaffProfile(params);
}

class GetStaffDirectoryParams extends Equatable {
  const GetStaffDirectoryParams({
    required this.compoundId,
    this.group,
  });

  final int compoundId;
  final String? group;

  @override
  List<Object?> get props => [compoundId, group];
}

/// staff_list: all, security, maintenance or offices.
class GetStaffDirectory
    extends UseCase<List<StaffDirectoryEntity>, GetStaffDirectoryParams> {
  const GetStaffDirectory(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<List<StaffDirectoryEntity>> call(
          GetStaffDirectoryParams params) =>
      _repository.getStaff(compoundId: params.compoundId, group: params.group);
}

class ScheduleAdminShiftParams extends Equatable {
  const ScheduleAdminShiftParams({
    required this.staffMemberId,
    required this.roleKey,
    this.postId,
    required this.workDate,
    required this.period,
    required this.isStandby,
  });

  final String staffMemberId;
  final String roleKey;
  final int? postId;
  final String workDate;
  final String period;
  final bool isStandby;

  @override
  List<Object?> get props =>
      [staffMemberId, roleKey, postId, workDate, period, isStandby];
}

/// schedule_shift.
class ScheduleAdminShift extends UseCase<void, ScheduleAdminShiftParams> {
  const ScheduleAdminShift(this._repository);

  final AdminRepository _repository;

  @override
  ResultVoid call(ScheduleAdminShiftParams params) => _repository.scheduleShift(
      staffMemberId: params.staffMemberId,
      roleKey: params.roleKey,
      postId: params.postId,
      workDate: params.workDate,
      period: params.period,
      isStandby: params.isStandby);
}

class SetAdminStaffStatusParams extends Equatable {
  const SetAdminStaffStatusParams({
    required this.staffMemberId,
    required this.status,
  });

  final String staffMemberId;
  final String status;

  @override
  List<Object?> get props => [staffMemberId, status];
}

/// set_staff_status.
class SetAdminStaffStatus extends UseCase<void, SetAdminStaffStatusParams> {
  const SetAdminStaffStatus(this._repository);

  final AdminRepository _repository;

  @override
  ResultVoid call(SetAdminStaffStatusParams params) =>
      _repository.setStaffStatus(
          staffMemberId: params.staffMemberId, status: params.status);
}

class UpdateAdminStaffMemberParams extends Equatable {
  const UpdateAdminStaffMemberParams({
    required this.staffMemberId,
    required this.roleKeys,
    this.trade,
    this.postId,
    this.postEn,
    this.postAr,
  });

  final String staffMemberId;
  final List<String> roleKeys;
  final String? trade;
  final int? postId;
  final String? postEn;
  final String? postAr;

  @override
  List<Object?> get props =>
      [staffMemberId, roleKeys, trade, postId, postEn, postAr];
}

/// update_staff_member.
class UpdateAdminStaffMember
    extends UseCase<void, UpdateAdminStaffMemberParams> {
  const UpdateAdminStaffMember(this._repository);

  final AdminRepository _repository;

  @override
  ResultVoid call(UpdateAdminStaffMemberParams params) =>
      _repository.updateStaffMember(
          staffMemberId: params.staffMemberId,
          roleKeys: params.roleKeys,
          trade: params.trade,
          postId: params.postId,
          postEn: params.postEn,
          postAr: params.postAr);
}

/// Calls of the Admin feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class AdminRemoteDataSource {
  Future<List<StaffDirectoryEntity>> getStaff(
      {required int compoundId, String? group});

  Future<AdminOverviewEntity> getOverview(int compoundId);

  Future<AdminRolesDirectoryEntity> getRoles(int compoundId);

  Future<AdminSettingsEntity> getSettings(int compoundId);

  Future<AdminShiftBoardEntity> getShiftBoard(
      {required int compoundId, required String date});

  Future<void> scheduleShift(
      {required String staffMemberId,
      required String roleKey,
      int? postId,
      required String workDate,
      required String period,
      required bool isStandby});

  Future<List<AdminCoverCandidateEntity>> getCoverCandidates(
      {required int compoundId, required String scheduleId});

  Future<void> assignCover(
      {required String scheduleId, required String staffMemberId});

  Future<List<AdminAttendanceRowEntity>> getAttendance(
      {required int compoundId, required String date});

  Future<List<AdminAuditEntryEntity>> getAuditLog(
      {required int compoundId,
      String? section,
      String? from,
      String? to,
      String? before,
      required int limit});

  Future<AdminStaffProfileEntity> getStaffProfile(String staffMemberId);

  Future<void> updateStaffMember(
      {required String staffMemberId,
      required List<String> roleKeys,
      String? trade,
      int? postId,
      String? postEn,
      String? postAr});

  Future<void> setStaffStatus(
      {required String staffMemberId, required String status});
}

class AdminRemoteDataSourceImpl implements AdminRemoteDataSource {
  AdminRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  @override
  Future<List<StaffDirectoryEntity>> getStaff({
    required int compoundId,
    String? group,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('staff_list', {
      'p_compound_id': compoundId,
      'p_group': group,
    });
    return [
      for (final row in rows)
        StaffDirectoryEntity(
          staffMemberId: row.readStringOrDefault('staff_member_id'),
          profileId: row.readIntOrNull('profile_id'),
          name: row.readStringOrDefault('name'),
          roles: row.readListOfStrings('roles'),
          status: row.readStringOrNull('status'),
          postArabic: row.readStringOrNull('post_a'),
          postEnglish: row.readStringOrNull('post_e'),
          isOnDuty: row.readBoolOrDefault('on_duty'),
        ),
    ];
  }

  @override
  Future<AdminOverviewEntity> getOverview(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'admin_overview',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    return AdminOverviewEntity(
      today: json.readStringOrNull('today'),
      entriesToday: json.readIntOrNull('entries_today') ?? 0,
      openTasks: json.readIntOrNull('open_tasks') ?? 0,
      openIncidents: json.readIntOrNull('open_incidents') ?? 0,
      guardsOnDuty: json.readIntOrNull('guards_on_duty') ?? 0,
      collectionPercent: json.readIntOrNull('collection_percent') ?? 0,
      needsDecision: [
        for (final item in json.readListOfMaps('needs_decision'))
          AdminOverviewDecisionEntity(
            id: item.readStringOrNull('schedule_id') ??
                item.readStringOrNull('id') ??
                '',
            kind: item.readStringOrNull('kind') ??
                item.readStringOrNull('type') ??
                'absence',
            title: item.readStringOrNull('title') ??
                item.readStringOrNull('name_a') ??
                item.readStringOrNull('name_e') ??
                item.readStringOrNull('name') ??
                '',
            line: item.readStringOrNull('line') ??
                item.readStringOrNull('period') ??
                item.readStringOrNull('detail') ??
                '',
          ),
      ],
    );
  }

  @override
  Future<AdminRolesDirectoryEntity> getRoles(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'admin_roles',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    return AdminRolesDirectoryEntity(
      roles: [
        for (final row in json.readListOfMaps('roles'))
          AdminRoleInfoEntity(
            key: row.readStringOrDefault('key'),
            groupKey: row.readStringOrNull('group_key'),
            titleAr: row.readStringOrDefault('title_a'),
            titleEn: row.readStringOrDefault('title_e'),
            requiresShiftStart: row.readBoolOrDefault('requires_shift_start'),
            staffCount: row.readIntOrNull('staff_count') ?? 0,
            permissionCodes: row.readListOfStrings('permission_codes'),
          ),
      ],
      permissions: [
        for (final row in json.readListOfMaps('permissions'))
          AdminPermissionInfoEntity(
            code: row.readStringOrDefault('code'),
            titleAr: row.readStringOrDefault('title_a'),
            titleEn: row.readStringOrDefault('title_e'),
            description: row.readStringOrNull('description'),
          ),
      ],
    );
  }

  @override
  Future<AdminSettingsEntity> getSettings(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'admin_settings',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    final settings =
        json.readMapOrNull('settings') ?? const <String, dynamic>{};
    return AdminSettingsEntity(
      bookingHorizonDays: settings.readIntOrNull('booking_horizon_days') ?? 0,
      bookingsPerUnitWeek:
          settings.readIntOrNull('bookings_per_unit_week') ?? 0,
      bookingReminderMinutes:
          settings.readIntOrNull('booking_reminder_minutes') ?? 0,
      bookingCheckinGraceMinutes:
          settings.readIntOrNull('booking_checkin_grace_minutes') ?? 0,
      cancellationFreeWindowHours:
          settings.readIntOrNull('cancellation_free_window_hours') ?? 0,
      allowRefundExceptionAfterWindow:
          settings.readBoolOrDefault('allow_refund_exception_after_window'),
      feeRates: [
        for (final rate in json.readListOfMaps('fee_rates'))
          AdminFeeRateEntity(
            id: rate.readStringOrDefault('id'),
            billType: rate.readStringOrDefault('bill_type'),
            period: rate.readStringOrDefault('period'),
            unitType: rate.readStringOrNull('unit_type'),
            amountPiastres: rate.readIntOrNull('amount_piastres') ?? 0,
            perSqm: rate.readBoolOrDefault('per_sqm'),
            payer: rate.readStringOrNull('payer'),
          ),
      ],
    );
  }

  @override
  Future<AdminShiftBoardEntity> getShiftBoard({
    required int compoundId,
    required String date,
  }) async {
    final params = {'p_compound_id': compoundId, 'p_date': date};
    final boardFuture =
        _rpc.callRpcFunctionReturningObject('admin_shift_board', params);
    final unguardedFuture =
        _rpc.callRpcFunctionReturningList('unguarded_shifts', params);
    final board = await boardFuture ?? const <String, dynamic>{};
    final unguardedRows = await unguardedFuture;
    return AdminShiftBoardEntity(
      date: board.readStringOrNull('date') ?? date,
      periods: board.readListOfStrings('periods'),
      posts: [
        for (final post in board.readListOfMaps('posts'))
          AdminShiftPostEntity(
            id: post.readIntOrNull('id') ?? 0,
            nameAr: post.readStringOrDefault('name_a'),
            nameEn: post.readStringOrDefault('name_e'),
            gateId: post.readIntOrNull('gate_id'),
            shifts: [
              for (final slot in post.readListOfMaps('shifts'))
                AdminShiftSlotEntity(
                  scheduleId: slot.readStringOrDefault('schedule_id'),
                  period: slot.readStringOrDefault('period'),
                  staffMemberId: slot.readStringOrNull('staff_member_id'),
                  profileId: slot.readIntOrNull('profile_id'),
                  nameAr: slot.readStringOrNull('name_a'),
                  nameEn: slot.readStringOrNull('name_e'),
                  status: slot.readStringOrNull('status'),
                  isStandby: slot.readBoolOrDefault('is_standby'),
                ),
            ],
          ),
      ],
      unguarded: [
        for (final row in unguardedRows)
          AdminUnguardedShiftEntity(
            postId: row.readIntOrNull('post_id') ?? 0,
            period: row.readStringOrDefault('period'),
            scheduleId: row.readStringOrDefault('schedule_id'),
          ),
      ],
    );
  }

  @override
  Future<void> scheduleShift({
    required String staffMemberId,
    required String roleKey,
    int? postId,
    required String workDate,
    required String period,
    required bool isStandby,
  }) =>
      _rpc.callRpcFunction('schedule_shift', {
        'p_staff_member_id': staffMemberId,
        'p_role_key': roleKey,
        'p_post_id': postId,
        'p_work_date': workDate,
        'p_period': period,
        'p_is_standby': isStandby,
      });

  @override
  Future<List<AdminCoverCandidateEntity>> getCoverCandidates({
    required int compoundId,
    required String scheduleId,
  }) async {
    final candidatesFuture = _rpc.callRpcFunctionReturningList(
      'cover_candidates',
      {'p_schedule_id': scheduleId},
    );
    final staffFuture = getStaff(compoundId: compoundId);
    final candidates = await candidatesFuture;
    final staff = await staffFuture;
    final nameByMember = {
      for (final s in staff) s.staffMemberId: s.name,
    };
    final nameByProfile = {
      for (final s in staff)
        if (s.profileId != null) s.profileId!: s.name,
    };
    return [
      for (final row in candidates)
        () {
          final memberId = row.readStringOrDefault('staff_member_id');
          final profileId = row.readIntOrNull('profile_id') ?? 0;
          return AdminCoverCandidateEntity(
            staffMemberId: memberId,
            profileId: profileId,
            isStandby: row.readBoolOrDefault('is_standby'),
            name: nameByMember[memberId] ?? nameByProfile[profileId],
          );
        }(),
    ];
  }

  @override
  Future<void> assignCover({
    required String scheduleId,
    required String staffMemberId,
  }) =>
      _rpc.callRpcFunction('assign_cover', {
        'p_schedule_id': scheduleId,
        'p_staff_member_id': staffMemberId,
      });

  @override
  Future<List<AdminAttendanceRowEntity>> getAttendance({
    required int compoundId,
    required String date,
  }) async {
    final rowsFuture = _rpc.callRpcFunctionReturningList('attendance', {
      'p_compound_id': compoundId,
      'p_date': date,
    });
    final staffFuture = getStaff(compoundId: compoundId);
    final rows = await rowsFuture;
    final staff = await staffFuture;
    final nameByMember = {
      for (final s in staff) s.staffMemberId: s.name,
    };
    final nameByProfile = {
      for (final s in staff)
        if (s.profileId != null) s.profileId!: s.name,
    };
    return [
      for (final row in rows)
        () {
          final memberId = row.readStringOrDefault('staff_member_id');
          final profileId = row.readIntOrNull('profile_id') ?? 0;
          return AdminAttendanceRowEntity(
            staffMemberId: memberId,
            profileId: profileId,
            name: nameByProfile[profileId] ?? nameByMember[memberId],
            expectedAt: row.readLocalDateTimeOrNull('expected_at'),
            startedAt: row.readLocalDateTimeOrNull('started_at'),
            state: row.readStringOrDefault('state'),
          );
        }(),
    ];
  }

  @override
  Future<List<AdminAuditEntryEntity>> getAuditLog({
    required int compoundId,
    String? section,
    String? from,
    String? to,
    String? before,
    required int limit,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('audit_log', {
      'p_compound_id': compoundId,
      'p_section': section,
      'p_from': from,
      'p_to': to,
      'p_before': before,
      'p_limit': limit,
    });
    return [
      for (final row in rows)
        AdminAuditEntryEntity(
          id: row.readStringOrDefault('id'),
          section: row.readStringOrDefault('section'),
          action: row.readStringOrDefault('action'),
          subjectType: row.readStringOrNull('subject_type'),
          subjectId: row.readStringOrNull('subject_id'),
          createdAt: row.readLocalDateTimeOrNull('created_at'),
          actorProfileId: row.readIntOrNull('actor_profile_id'),
          actorName: row.readStringOrNull('actor_name'),
          actorNameEn: row.readStringOrNull('actor_name_e'),
          subjectName: row.readStringOrNull('subject_name'),
          subjectNameEn: row.readStringOrNull('subject_name_e'),
        ),
    ];
  }

  @override
  Future<AdminStaffProfileEntity> getStaffProfile(String staffMemberId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'staff_profile',
          {'p_staff_member_id': staffMemberId},
        ) ??
        const <String, dynamic>{};
    final post = json.readMapOrNull('post');
    return AdminStaffProfileEntity(
      staffMemberId: json.readStringOrNull('staff_member_id') ?? staffMemberId,
      profileId: json.readIntOrNull('profile_id'),
      status: json.readStringOrNull('status'),
      trade: json.readStringOrNull('trade'),
      postArabic: post?.readStringOrNull('name_a'),
      postEnglish: post?.readStringOrNull('name_e'),
      name: json.readStringOrDefault('name'),
      roles: json.readListOfStrings('roles'),
      maskedNationalId: json.readStringOrNull('masked_national_id'),
      phone: json.readStringOrNull('phone'),
      shiftsThisWeek: [
        for (final shift in json.readListOfMaps('shifts_this_week'))
          AdminStaffShiftItemEntity(
            workDate: shift.readStringOrDefault('work_date'),
            period: shift.readStringOrDefault('period'),
            roleKey: shift.readStringOrNull('role_key'),
            isStandby: shift.readBoolOrDefault('is_standby'),
          ),
      ],
    );
  }

  @override
  Future<void> updateStaffMember({
    required String staffMemberId,
    required List<String> roleKeys,
    String? trade,
    int? postId,
    String? postEn,
    String? postAr,
  }) =>
      _rpc.callRpcFunction('update_staff_member', {
        'p_staff_member_id': staffMemberId,
        'p_role_keys': roleKeys,
        'p_trade': trade,
        'p_post_id': postId,
        'p_post_e': postEn,
        'p_post_a': postAr,
      });

  @override
  Future<void> setStaffStatus({
    required String staffMemberId,
    required String status,
  }) async {
    final actorProfileId =
        await _rpc.callRpcFunctionReturningScalar<int>('auth_profile_id');
    await _rpc.callRpcFunction('set_staff_status', {
      'p_actor_profile_id': actorProfileId,
      'p_staff_member_id': staffMemberId,
      'p_status': status,
    });
  }
}

class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl(this._remote);

  final AdminRemoteDataSource _remote;

  @override
  ResultFuture<List<StaffDirectoryEntity>> getStaff(
          {required int compoundId, String? group}) =>
      runAndCatchFailure(
          () => _remote.getStaff(compoundId: compoundId, group: group));

  @override
  ResultFuture<AdminOverviewEntity> getOverview(int compoundId) =>
      runAndCatchFailure(() => _remote.getOverview(compoundId));

  @override
  ResultFuture<AdminRolesDirectoryEntity> getRoles(int compoundId) =>
      runAndCatchFailure(() => _remote.getRoles(compoundId));

  @override
  ResultFuture<AdminSettingsEntity> getSettings(int compoundId) =>
      runAndCatchFailure(() => _remote.getSettings(compoundId));

  @override
  ResultFuture<AdminShiftBoardEntity> getShiftBoard(
          {required int compoundId, required String date}) =>
      runAndCatchFailure(
          () => _remote.getShiftBoard(compoundId: compoundId, date: date));

  @override
  ResultVoid scheduleShift(
          {required String staffMemberId,
          required String roleKey,
          int? postId,
          required String workDate,
          required String period,
          required bool isStandby}) =>
      runAndCatchFailure(() => _remote.scheduleShift(
          staffMemberId: staffMemberId,
          roleKey: roleKey,
          postId: postId,
          workDate: workDate,
          period: period,
          isStandby: isStandby));

  @override
  ResultFuture<List<AdminCoverCandidateEntity>> getCoverCandidates(
          {required int compoundId, required String scheduleId}) =>
      runAndCatchFailure(() => _remote.getCoverCandidates(
          compoundId: compoundId, scheduleId: scheduleId));

  @override
  ResultVoid assignCover(
          {required String scheduleId, required String staffMemberId}) =>
      runAndCatchFailure(() => _remote.assignCover(
          scheduleId: scheduleId, staffMemberId: staffMemberId));

  @override
  ResultFuture<List<AdminAttendanceRowEntity>> getAttendance(
          {required int compoundId, required String date}) =>
      runAndCatchFailure(
          () => _remote.getAttendance(compoundId: compoundId, date: date));

  @override
  ResultFuture<List<AdminAuditEntryEntity>> getAuditLog(
          {required int compoundId,
          String? section,
          String? from,
          String? to,
          String? before,
          required int limit}) =>
      runAndCatchFailure(() => _remote.getAuditLog(
          compoundId: compoundId,
          section: section,
          from: from,
          to: to,
          before: before,
          limit: limit));

  @override
  ResultFuture<AdminStaffProfileEntity> getStaffProfile(String staffMemberId) =>
      runAndCatchFailure(() => _remote.getStaffProfile(staffMemberId));

  @override
  ResultVoid updateStaffMember(
          {required String staffMemberId,
          required List<String> roleKeys,
          String? trade,
          int? postId,
          String? postEn,
          String? postAr}) =>
      runAndCatchFailure(() => _remote.updateStaffMember(
          staffMemberId: staffMemberId,
          roleKeys: roleKeys,
          trade: trade,
          postId: postId,
          postEn: postEn,
          postAr: postAr));

  @override
  ResultVoid setStaffStatus(
          {required String staffMemberId, required String status}) =>
      runAndCatchFailure(() =>
          _remote.setStaffStatus(staffMemberId: staffMemberId, status: status));
}

class AdminAuditState extends Equatable {
  const AdminAuditState({
    this.sectionIndex = 0,
    this.extraEntries = const {},
    this.finishedSections = const {},
  });

  final int sectionIndex;
  final Map<int, List<AdminAuditEntryEntity>> extraEntries;
  final Set<int> finishedSections;

  List<AdminAuditEntryEntity> extraOf(int index) =>
      extraEntries[index] ?? const [];

  @override
  List<Object?> get props => [sectionIndex, extraEntries, finishedSections];
}

class AdminAuditCubit extends Cubit<AdminAuditState> {
  AdminAuditCubit() : super(const AdminAuditState());

  void selectSection(int index) => emit(AdminAuditState(
        sectionIndex: index,
        extraEntries: state.extraEntries,
        finishedSections: state.finishedSections,
      ));

  void addPage(int index, List<AdminAuditEntryEntity> page, int pageSize) =>
      emit(AdminAuditState(
        sectionIndex: state.sectionIndex,
        extraEntries: {
          ...state.extraEntries,
          index: [...state.extraOf(index), ...page],
        },
        finishedSections: page.length < pageSize
            ? {...state.finishedSections, index}
            : state.finishedSections,
      ));
}

abstract final class AdminRoutes {
  static const String overview = '/admin/overview';
  static const String staff = '/admin/staff';
  static const String addSegment = 'add';
  static const String add = '$staff/$addSegment';
  static const String roleSegment = 'role';
  static const String addRole = '$add/$roleSegment';
  static const String idParam = 'id';
  static const String profileSegment = 'member/:$idParam';
  static const String more = '/admin/more';
  static const String shiftsSegment = 'shifts';
  static const String shifts = '$more/$shiftsSegment';
  static const String coverSegment = 'cover/:$idParam';
  static const String attendanceSegment = 'attendance';
  static const String attendance = '$more/$attendanceSegment';
  static const String rolesSegment = 'roles';
  static const String roles = '$more/$rolesSegment';
  static const String roleDetailSegment = 'role/:$idParam';
  static const String auditSegment = 'audit';
  static const String audit = '$more/$auditSegment';
  static const String settings = '/admin/settings';
  static const String policySegment = 'policy';
  static const String policy = '$settings/$policySegment';
  static const String subscriptionSegment = 'subscription';
  static const String subscription = '$settings/$subscriptionSegment';

  static String profile(String id) => '$staff/member/$id';

  static String cover(String id) => '$shifts/cover/$id';

  static String overviewCover(String id) => '$overview/cover/$id';

  static const String overviewAttendance = '$overview/$attendanceSegment';

  static String role(String id) => '$roles/role/$id';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'overview':
        return AppEnv.hasBackend
            ? const StaffAdminOverviewScreen()
            : const AdminOverviewScreen();
      case 'staff':
        return AppEnv.hasBackend
            ? const StaffAdminStaffScreen()
            : const AdminStaffScreen();
      case 'settings':
        return AppEnv.hasBackend
            ? const StaffAdminSettingsScreen()
            : const AdminSettingsScreen();
      case 'more':
        return const AdminMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'overview' => [
          _coverRoute(rootNavigatorKey),
          _attendanceRoute(rootNavigatorKey)
        ],
      'staff' => [
          GoRoute(
            path: addSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const AdminAddStaffScreen(),
            routes: [
              GoRoute(
                path: roleSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const AdminAddStaffRoleScreen(),
              ),
            ],
          ),
          GoRoute(
            path: profileSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffAdminProfileScreen(memberId: _id(state))
                : AdminProfileScreen(memberId: _id(state)),
          ),
        ],
      'more' => [
          GoRoute(
            path: shiftsSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffAdminShiftsScreen()
                : const AdminShiftsScreen(),
            routes: [_coverRoute(rootNavigatorKey)],
          ),
          _attendanceRoute(rootNavigatorKey),
          GoRoute(
            path: auditSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffAdminAuditScreen()
                : const AdminAuditScreen(),
          ),
          GoRoute(
            path: rolesSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffAdminRolesScreen()
                : const AdminRolesScreen(),
            routes: [
              GoRoute(
                path: roleDetailSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => AppEnv.hasBackend
                    ? StaffAdminRoleScreen(roleId: _id(state))
                    : AdminRoleScreen(roleId: _id(state)),
              ),
            ],
          ),
        ],
      'settings' => [
          GoRoute(
            path: policySegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const AdminPolicyScreen(),
          ),
          GoRoute(
            path: subscriptionSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const AdminSubscriptionScreen(),
          ),
        ],
      _ => const [],
    };
  }

  static String _id(GoRouterState state) => state.pathParameters[idParam] ?? '';

  static GoRoute _coverRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: coverSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? StaffAdminCoverScreen(shiftId: _id(state))
            : AdminCoverScreen(shiftId: _id(state)),
      );

  static GoRoute _attendanceRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: attendanceSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? const StaffAdminAttendanceScreen()
            : const AdminAttendanceScreen(),
      );
}

class AdminAddStaffRoleScreen extends StatelessWidget {
  const AdminAddStaffRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = LocaleKeys.adminSampleAdelName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminAddStaffRoleTitle.tr()),
      body: AdminAddStaffRoleBody(
        name: name,
        role: LocaleKeys.adminSampleGateOfficer.tr(),
        placeShift: LocaleKeys.adminSampleServiceGateEvening.tr(),
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.adminAddStaffInviteHint.tr(namedArgs: {'name': name}),
        primary: AppPrimaryButton(
          label: LocaleKeys.adminAddStaffSendInvite.tr(),
          icon: AppIcons.send,
          onPressed: () => context.go(AdminRoutes.staff),
        ),
      ),
    );
  }
}

class AdminAddStaffScreen extends StatelessWidget {
  const AdminAddStaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminStaffAdd.tr()),
      body: AdminAddStaffBody(
        name: LocaleKeys.adminSampleAdelName.tr(),
        phone: '01155667788',
        nationalId: '28805120101234',
        isFrontCaptured: true,
        isBackCaptured: false,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.adminAddStaffHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.adminAddStaffNext.tr(),
          icon: forwardArrowIcon(context),
          onPressed: () => context.push(AdminRoutes.addRole),
        ),
      ),
    );
  }
}

class AdminAttendanceScreen extends StatelessWidget {
  const AdminAttendanceScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.adminAttendanceLate.tr(),
        LocaleKeys.adminAttendanceAbsent.tr(),
      ];

  String _arrived(String expected, String arrived) =>
      LocaleKeys.adminAttendanceExpectedArrived.tr(
        namedArgs: {
          'time': formatClock(expected),
          'arrived': formatClock(arrived)
        },
      );

  List<AdminAttendanceEntity> get _people => [
        AdminAttendanceEntity(
          id: 'ayman-farouk',
          letter: LocaleKeys.adminSampleAymanLetter.tr(),
          name: LocaleKeys.adminSampleAymanName.tr(),
          line: LocaleKeys.adminAttendanceExpectedNoClockIn
              .tr(namedArgs: {'time': formatClock('14:00')}),
          isLate: true,
        ),
        AdminAttendanceEntity(
          id: 'mahmoud-fathy',
          letter: LocaleKeys.adminSampleMahmoudLetter.tr(),
          name: LocaleKeys.adminSampleMahmoudName.tr(),
          line: _arrived('06:00', '05:54'),
          isLate: false,
        ),
        AdminAttendanceEntity(
          id: 'tamer-saleh',
          letter: LocaleKeys.adminSampleTamerLetter.tr(),
          name: LocaleKeys.adminSampleTamerName.tr(),
          line: _arrived('08:00', '07:58'),
          isLate: false,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminMoreAttendance.tr()),
      body: AdminAttendanceBody(
        filters: _filters,
        facts: [
          AppFactData(
              number: ltrIsolate('19'),
              words: LocaleKeys.adminAttendanceOnTime.tr()),
          AppFactData(
              number: ltrIsolate('1'),
              words: LocaleKeys.adminAttendanceLateWords.tr()),
          AppFactData(
              number: ltrIsolate('1'),
              words: LocaleKeys.adminAttendanceAbsentWords.tr()),
        ],
        people: _people,
      ),
    );
  }
}

class AdminAuditScreen extends StatelessWidget {
  const AdminAuditScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.adminAuditGates.tr(),
        LocaleKeys.adminAuditMaintenance.tr(),
        LocaleKeys.adminAuditResidents.tr(),
        LocaleKeys.adminAuditFinance.tr(),
      ];

  List<AdminLogEntryEntity> get _entries => [
        AdminLogEntryEntity(
          icon: AppIcons.logIn,
          sentence: LocaleKeys.adminAuditVisitorAllowed.tr(
            namedArgs: {
              'staff': LocaleKeys.adminSampleMahmoudName.tr(),
              'resident': LocaleKeys.adminSampleOmarName.tr()
            },
          ),
          area: LocaleKeys.adminAuditGates.tr(),
          time: formatClock('10:42'),
        ),
        AdminLogEntryEntity(
          icon: AppIcons.circleCheck,
          sentence: LocaleKeys.adminAuditTaskDone
              .tr(namedArgs: {'staff': LocaleKeys.adminSampleTamerName.tr()}),
          area: LocaleKeys.adminAuditMaintenance.tr(),
          time: formatClock('09:10'),
        ),
        AdminLogEntryEntity(
          icon: AppIcons.undo2,
          sentence: LocaleKeys.adminAuditRefundAccepted.tr(
            namedArgs: {
              'staff': LocaleKeys.adminSampleAhmedLotfy.tr(),
              'amount': formatMoney(1500)
            },
          ),
          area: LocaleKeys.adminAuditFinance.tr(),
          time: formatClock('08:55'),
        ),
        AdminLogEntryEntity(
          icon: AppIcons.userCheck,
          sentence: LocaleKeys.adminAuditTenantApproved.tr(
            namedArgs: {
              'staff': LocaleKeys.adminSampleSalma.tr(),
              'tenant': LocaleKeys.adminSampleKarimAdel.tr()
            },
          ),
          area: LocaleKeys.adminAuditResidents.tr(),
          time: formatClock('08:30'),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminMoreAudit.tr()),
      body: AdminAuditBody(filters: _filters, entries: _entries),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
            label: LocaleKeys.adminAuditDownload.tr(),
            icon: AppIcons.download,
            onPressed: () {}),
      ),
    );
  }
}

class AdminCoverScreen extends StatelessWidget {
  const AdminCoverScreen({super.key, required this.shiftId});

  final String shiftId;

  List<AppChoiceData> get _people => [
        AppChoiceData(
          icon: AppIcons.user,
          title: LocaleKeys.adminSampleWaleedName.tr(),
          line: LocaleKeys.adminSampleWaleedLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.user,
          title: LocaleKeys.adminSampleSherifName.tr(),
          line: LocaleKeys.adminSampleSherifLine
              .tr(namedArgs: {'time': formatClock('14:00')}),
        ),
        AppChoiceData(
          icon: AppIcons.user,
          title: LocaleKeys.adminSampleAymanName.tr(),
          line: LocaleKeys.adminSampleAymanLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminCoverTitle.tr()),
      body: AdminCoverBody(
        gateName: LocaleKeys.adminShiftsServiceGate.tr(),
        when: LocaleKeys.adminCoverNightRange
            .tr(namedArgs: {'range': formatTimeRange('22:00', '06:00')}),
        people: _people,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.adminCoverHint
            .tr(namedArgs: {'name': LocaleKeys.adminSampleWaleedName.tr()}),
        primary: AppPrimaryButton(
          label: LocaleKeys.adminCoverSave.tr(),
          icon: AppIcons.check,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class AdminMoreScreen extends StatelessWidget {
  const AdminMoreScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.logOut,
      title: LocaleKeys.commonSignOutTitle.tr(),
      message: LocaleKeys.commonSignOutLine.tr(),
      confirmLabel: LocaleKeys.commonSignOut.tr(),
      confirmIcon: AppIcons.logOut,
    );
    if (isConfirmed && context.mounted) {
      await StaffEntryNavigation.signOutAndLeave(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.light,
      hasTabBar: true,
      body: AdminMoreBody(
        rolesCount: 12,
        onShiftsPressed: () => context.push(AdminRoutes.shifts),
        onAttendancePressed: () => context.push(AdminRoutes.attendance),
        onRolesPressed: () => context.push(AdminRoutes.roles),
        onAuditPressed: () => context.push(AdminRoutes.audit),
        onSignOutPressed: () => _signOut(context),
      ),
    );
  }
}

class AdminOverviewScreen extends StatelessWidget {
  const AdminOverviewScreen({super.key});

  List<AdminDecisionEntity> get _decisions => [
        AdminDecisionEntity(
          id: 'ayman-no-show',
          kind: AdminDecisionKind.absence,
          icon: AppIcons.userX,
          title: LocaleKeys.adminSampleAymanNoShow.tr(),
          line: LocaleKeys.adminSampleAymanNoShowLine
              .tr(namedArgs: {'time': formatClock('14:00')}),
        ),
        AdminDecisionEntity(
          id: 'service-gate-night',
          kind: AdminDecisionKind.uncoveredShift,
          icon: AppIcons.shieldAlert,
          title: LocaleKeys.adminSampleServiceGateUnguarded.tr(),
          line: LocaleKeys.adminSampleWednesdayNight.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: AdminOverviewBody(
        staffName: StaffCompound.nameOr(
          LocaleKeys.rolesAdminStaff.tr(),
          languageCode: context.locale.languageCode,
        ),
        roleLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.rolesAdminTitle.tr(),
            'post': LocaleKeys.rolesAdminPost.tr()
          },
        ),
        entriesToday: 128,
        openTasks: 4,
        decisions: _decisions,
        facts: [
          AppFactData(
              number: ltrIsolate('2'),
              words: LocaleKeys.adminOverviewOpenIncidents.tr()),
          AppFactData(
            number: ltrIsolate('6'),
            words: LocaleKeys.adminOverviewGuardsOnDuty
                .tr(namedArgs: {'total': ltrIsolate('7')}),
          ),
          AppFactData(
              number: ltrIsolate('77%'),
              words: LocaleKeys.adminOverviewCollection.tr()),
        ],
        onDecisionPressed: (decision) => context.push(switch (decision.kind) {
          AdminDecisionKind.absence => AdminRoutes.overviewAttendance,
          AdminDecisionKind.uncoveredShift =>
            AdminRoutes.overviewCover(decision.id),
        }),
      ),
    );
  }
}

class AdminPolicyScreen extends StatelessWidget {
  const AdminPolicyScreen({super.key});

  List<String> get _limits => [
        for (final hours in [12, 24, 48])
          LocaleKeys.adminPolicyBefore
              .tr(namedArgs: {'hours': ltrIsolate('$hours')}),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminSettingsPolicy.tr()),
      body: AdminPolicyBody(
        limits: _limits,
        initialLimitIndex: 2,
        impactLine: LocaleKeys.adminPolicyImpactLine
            .tr(namedArgs: {'count': ltrIsolate('18')}),
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
          label: LocaleKeys.adminPolicySave.tr(),
          icon: AppIcons.check,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key, required this.memberId});

  final String memberId;

  String get _name => LocaleKeys.adminSampleMahmoudName.tr();

  Future<void> _stop(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.ban,
      title: LocaleKeys.adminProfileStopTitle.tr(namedArgs: {'name': _name}),
      message: LocaleKeys.adminProfileStopLine.tr(),
      confirmLabel: LocaleKeys.adminProfileStop.tr(),
      confirmIcon: AppIcons.ban,
      cancelLabel: LocaleKeys.commonBack.tr(),
    );
    if (isConfirmed && context.mounted) context.go(AdminRoutes.staff);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminProfileTitle.tr()),
      body: AdminProfileBody(
        letter: LocaleKeys.adminSampleMahmoudLetter.tr(),
        name: _name,
        role: LocaleKeys.adminSampleMahmoudRole.tr(),
        isOnShift: true,
        facts: [
          AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.adminProfileShift.tr(),
            value: formatTimeRange('06:00', '14:00'),
          ),
          AppInfoLineData(
            icon: AppIcons.calendarCheck,
            label: LocaleKeys.adminProfileAttendance.tr(),
            value: LocaleKeys.adminProfileDaysOf.tr(namedArgs: {
              'done': ltrIsolate('24'),
              'total': ltrIsolate('24')
            }),
          ),
          AppInfoLineData(
            icon: AppIcons.idCard,
            label: LocaleKeys.adminProfileNationalId.tr(),
            value: ltrIsolate('29001011234567'),
          ),
          AppInfoLineData(
            icon: AppIcons.phone,
            label: LocaleKeys.adminProfilePhone.tr(),
            value: formatPhone('01012345601'),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.adminProfileStop.tr(),
          icon: AppIcons.ban,
          onPressed: () => _stop(context),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.adminProfileEditRole.tr(),
          icon: AppIcons.userCog,
          onPressed: () {},
        ),
      ),
    );
  }
}

class AdminRoleScreen extends StatelessWidget {
  const AdminRoleScreen({super.key, required this.roleId});

  final String roleId;

  List<String> get _permissions => [
        LocaleKeys.adminRolesScan.tr(),
        LocaleKeys.adminRolesNewVisitor.tr(),
        LocaleKeys.adminRolesRefuse.tr(),
        LocaleKeys.adminRolesSearchResidents.tr(),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminSampleGateOfficer.tr()),
      body: AdminRoleBody(permissions: _permissions),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.adminRolesHint.tr(namedArgs: {'count': ltrIsolate('6')}),
        primary: AppPrimaryButton(
          label: LocaleKeys.adminRolesSave.tr(),
          icon: AppIcons.check,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class AdminRolesScreen extends StatelessWidget {
  const AdminRolesScreen({super.key});

  String _people(int count) => LocaleKeys.adminRolesPeople
      .tr(namedArgs: {'count': ltrIsolate('$count')});

  List<AdminRoleEntity> get _roles => [
        AdminRoleEntity(
            id: 'gate',
            icon: AppIcons.scanLine,
            name: LocaleKeys.adminSampleGateOfficer.tr(),
            people: _people(6)),
        AdminRoleEntity(
          id: 'security',
          icon: AppIcons.shield,
          name: LocaleKeys.rolesSecurityTitle.tr(),
          people: LocaleKeys.adminRolesOnePerson.tr(),
        ),
        AdminRoleEntity(
          id: 'emergency',
          icon: AppIcons.heartPulse,
          name: LocaleKeys.rolesEmergencyTitle.tr(),
          people: LocaleKeys.adminRolesOnePerson.tr(),
        ),
        AdminRoleEntity(
            id: 'tech',
            icon: AppIcons.wrench,
            name: LocaleKeys.rolesTechTitle.tr(),
            people: _people(5)),
        AdminRoleEntity(
          id: 'planner',
          icon: AppIcons.calendarCog,
          name: LocaleKeys.rolesPlannerTitle.tr(),
          people: LocaleKeys.adminRolesOnePerson.tr(),
        ),
        AdminRoleEntity(
          id: 'desk',
          icon: AppIcons.inbox,
          name: LocaleKeys.rolesDeskTitle.tr(),
          people: LocaleKeys.adminRolesTwoPeople.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminMoreRoles.tr()),
      body: AdminRolesBody(
        countLine: LocaleKeys.adminRolesCount
            .tr(namedArgs: {'count': ltrIsolate('12')}),
        roles: _roles,
        onRolePressed: (role) => context.push(AdminRoutes.role(role.id)),
      ),
    );
  }
}

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  List<AdminSettingEntity> get _settings => [
        AdminSettingEntity(
          kind: AdminSettingKind.gates,
          icon: AppIcons.doorOpen,
          title: LocaleKeys.adminSettingsGates.tr(),
          line: LocaleKeys.adminSettingsGatesLine.tr(),
        ),
        AdminSettingEntity(
          kind: AdminSettingKind.facilities,
          icon: AppIcons.building2,
          title: LocaleKeys.adminSettingsFacilities.tr(),
          line: LocaleKeys.adminSettingsFacilitiesLine.tr(),
        ),
        AdminSettingEntity(
          kind: AdminSettingKind.fees,
          icon: AppIcons.receipt,
          title: LocaleKeys.adminSettingsFees.tr(),
          line: LocaleKeys.adminSettingsFeesLine.tr(),
        ),
        AdminSettingEntity(
          kind: AdminSettingKind.policy,
          icon: AppIcons.undo2,
          title: LocaleKeys.adminSettingsPolicy.tr(),
          line: LocaleKeys.adminSettingsPolicyLine.tr(),
        ),
        AdminSettingEntity(
          kind: AdminSettingKind.visitorRules,
          icon: AppIcons.users,
          title: LocaleKeys.adminSettingsVisitorRules.tr(),
          line: LocaleKeys.adminSettingsVisitorRulesLine.tr(),
        ),
        AdminSettingEntity(
          kind: AdminSettingKind.subscription,
          icon: AppIcons.badgeCheck,
          title: LocaleKeys.adminSettingsSubscription.tr(),
          line: LocaleKeys.adminSettingsSubscriptionLine.tr(namedArgs: {
            'used': ltrIsolate('312'),
            'total': ltrIsolate('320')
          }),
        ),
      ];

  void _open(BuildContext context, AdminSettingEntity setting) {
    switch (setting.kind) {
      case AdminSettingKind.policy:
        context.push(AdminRoutes.policy);
      case AdminSettingKind.subscription:
        context.push(AdminRoutes.subscription);
      case AdminSettingKind.gates:
      case AdminSettingKind.facilities:
      case AdminSettingKind.fees:
      case AdminSettingKind.visitorRules:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: AdminSettingsBody(
        subtitle: LocaleKeys.adminSettingsSubtitle
            .tr(namedArgs: {'compound': LocaleKeys.rolesAdminPost.tr()}),
        settings: _settings,
        onSettingPressed: (setting) => _open(context, setting),
      ),
    );
  }
}

class AdminShiftsScreen extends StatelessWidget {
  const AdminShiftsScreen({super.key});

  List<String> get _days => [
        LocaleKeys.adminShiftsWednesday.tr(),
        LocaleKeys.adminShiftsThursday.tr(),
        LocaleKeys.adminShiftsFriday.tr(),
        LocaleKeys.adminShiftsSaturday.tr(),
        LocaleKeys.adminShiftsSunday.tr(),
      ];

  List<AdminGateShiftsEntity> get _gates => [
        AdminGateShiftsEntity(
          id: 'main-gate',
          gateName: LocaleKeys.adminShiftsMainGate.tr(),
          morning: LocaleKeys.adminSampleMahmoudName.tr(),
          evening: LocaleKeys.adminSampleAymanName.tr(),
          night: LocaleKeys.adminSampleHusamName.tr(),
        ),
        AdminGateShiftsEntity(
          id: 'service-gate',
          gateName: LocaleKeys.adminShiftsServiceGate.tr(),
          morning: LocaleKeys.adminSampleEmadName.tr(),
          evening: LocaleKeys.adminSampleAdelName.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminMoreShifts.tr()),
      body: AdminShiftsBody(
        days: _days,
        gates: _gates,
        onCoverPressed: (gate) => context.push(AdminRoutes.cover(gate.id)),
      ),
    );
  }
}

class AdminStaffScreen extends StatelessWidget {
  const AdminStaffScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.adminStaffSecurity.tr(),
        LocaleKeys.adminStaffMaintenance.tr(),
        LocaleKeys.adminStaffOffices.tr(),
      ];

  List<AdminStaffMemberEntity> get _members => [
        AdminStaffMemberEntity(
          id: 'mahmoud-fathy',
          letter: LocaleKeys.adminSampleMahmoudLetter.tr(),
          name: LocaleKeys.adminSampleMahmoudName.tr(),
          role: LocaleKeys.adminSampleMahmoudRole.tr(),
          isOnShift: true,
        ),
        AdminStaffMemberEntity(
          id: 'hani-shawky',
          letter: LocaleKeys.adminSampleHaniLetter.tr(),
          name: LocaleKeys.adminSampleHaniName.tr(),
          role: LocaleKeys.adminSampleHaniRole.tr(),
          isOnShift: true,
        ),
        AdminStaffMemberEntity(
          id: 'tamer-saleh',
          letter: LocaleKeys.adminSampleTamerLetter.tr(),
          name: LocaleKeys.adminSampleTamerName.tr(),
          role: LocaleKeys.adminSampleTamerRole.tr(),
          isOnShift: true,
        ),
        AdminStaffMemberEntity(
          id: 'mai-adel',
          letter: LocaleKeys.adminSampleMaiLetter.tr(),
          name: LocaleKeys.adminSampleMaiName.tr(),
          role: LocaleKeys.adminSampleMaiRole.tr(),
          isOnShift: false,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: AdminStaffBody(
        subtitle: LocaleKeys.adminStaffSubtitle.tr(
          namedArgs: {
            'count': ltrIsolate('21'),
            'compound': LocaleKeys.rolesAdminPost.tr()
          },
        ),
        filters: _filters,
        members: _members,
        onMemberPressed: (member) =>
            context.push(AdminRoutes.profile(member.id)),
        onAddPressed: () => context.push(AdminRoutes.add),
      ),
    );
  }
}

class AdminSubscriptionScreen extends StatelessWidget {
  const AdminSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminSettingsSubscription.tr()),
      body: AdminSubscriptionBody(
        units: LocaleKeys.adminSubscriptionUnits
            .tr(namedArgs: {'count': ltrIsolate('312')}),
        ofPlan: LocaleKeys.adminSubscriptionOfPlan
            .tr(namedArgs: {'count': ltrIsolate('320')}),
        facts: [
          AppInfoLineData(
            icon: AppIcons.package,
            label: LocaleKeys.adminSubscriptionPlan.tr(),
            value: LocaleKeys.adminSubscriptionBusiness.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.calendar,
            label: LocaleKeys.adminSubscriptionRenewal.tr(),
            value: LocaleKeys.adminSubscriptionJan1.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.house,
            label: LocaleKeys.adminSubscriptionRemaining.tr(),
            value: LocaleKeys.adminSubscriptionRemainingUnits
                .tr(namedArgs: {'count': ltrIsolate('8')}),
          ),
        ],
        limitLine: LocaleKeys.adminSubscriptionNearLimitLine
            .tr(namedArgs: {'count': ltrIsolate('320')}),
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
            label: LocaleKeys.adminSubscriptionIncrease.tr(),
            icon: AppIcons.plus,
            onPressed: () {}),
      ),
    );
  }
}

String _isoDateOf(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

class StaffAdminShiftsScreen extends StatefulWidget {
  const StaffAdminShiftsScreen({super.key});

  @override
  State<StaffAdminShiftsScreen> createState() => _StaffAdminShiftsScreenState();
}

class _StaffAdminShiftsScreenState extends State<StaffAdminShiftsScreen> {
  int _dayIndex = 0;

  List<DateTime> get _dates {
    final now = DateTime.now();
    return [for (var i = 0; i < 5; i++) now.add(Duration(days: i))];
  }

  static String? _nameForPeriod(
    AdminShiftPostEntity post,
    String period,
    bool isArabic,
  ) {
    for (final slot in post.shifts) {
      if (slot.period == period) {
        final name = isArabic
            ? (slot.nameAr ?? slot.nameEn)
            : (slot.nameEn ?? slot.nameAr);
        if (name != null && name.isNotEmpty) return name;
      }
    }
    return null;
  }

  Future<void> _scheduleFirstAvailable(
    BuildContext context,
    AdminShiftBoardEntity board,
    String workDate,
    VoidCallback reload,
  ) async {
    final staffResult = await StaffCompound.run(
      (compoundId) => serviceLocator<GetStaffDirectory>()(
        GetStaffDirectoryParams(compoundId: compoundId, group: 'security'),
      ),
    );
    if (!context.mounted) return;
    final staff = staffResult.toNullable() ?? const [];
    if (staff.isEmpty || board.posts.isEmpty) {
      context.showAppMessage(LocaleKeys.adminBackendNoStaff.tr());
      return;
    }
    final member = staff.first;
    final post = board.posts.first;
    final roleKey = member.roles.isNotEmpty ? member.roles.first : 'gate';
    final res = await serviceLocator<ScheduleAdminShift>()(
      ScheduleAdminShiftParams(
        staffMemberId: member.staffMemberId,
        roleKey: roleKey,
        postId: post.id,
        workDate: workDate,
        period: 'morning',
        isStandby: false,
      ),
    );
    if (!context.mounted) return;
    res.fold(
      context.showFailureMessage,
      (_) {
        context.showAppMessage(LocaleKeys.adminBackendShiftScheduled.tr());
        reload();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.adminMoreShifts.tr());
    final languageCode = context.locale.languageCode;
    final isArabic = languageCode == 'ar';
    final dates = _dates;
    final selectedDate = _isoDateOf(dates[_dayIndex]);
    return AppLoadView<AdminShiftBoardEntity>(
      key: ValueKey(selectedDate),
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminShiftBoard>()(
          GetAdminShiftBoardParams(
            compoundId: compoundId,
            date: selectedDate,
          ),
        ),
      ),
      backRow: backRow,
      builder: (context, board, reload) {
        final unguardedByPost = <int, String>{
          for (final u in board.unguarded) u.postId: u.scheduleId,
        };
        return AppScaffold(
          backRow: backRow,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminShiftsBody(
                days: [
                  for (final d in dates) dayAndDateOf(d, languageCode),
                ],
                initialDayIndex: _dayIndex,
                onDaySelected: (index) => setState(() => _dayIndex = index),
                gates: [
                  for (final post in board.posts)
                    AdminGateShiftsEntity(
                      id: unguardedByPost[post.id] ?? '${post.id}',
                      gateName: isArabic
                          ? (post.nameAr.isEmpty ? post.nameEn : post.nameAr)
                          : (post.nameEn.isEmpty ? post.nameAr : post.nameEn),
                      morning: _nameForPeriod(post, 'morning', isArabic) ??
                          LocaleKeys.adminShiftsUnguarded.tr(),
                      evening: _nameForPeriod(post, 'evening', isArabic) ??
                          LocaleKeys.adminShiftsUnguarded.tr(),
                      night: _nameForPeriod(post, 'night', isArabic),
                    ),
                ],
                onCoverPressed: (gate) async {
                  await context.push(AdminRoutes.cover(gate.id));
                  reload();
                },
              ),
              if (board.posts.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.calendar,
                  title: LocaleKeys.adminBackendNoShifts.tr(),
                  line: '',
                ),
            ],
          ),
          pinned: board.posts.isEmpty
              ? null
              : AppPinnedActions(
                  primary: AppPrimaryButton(
                    label: LocaleKeys.adminBackendScheduleShift.tr(),
                    icon: AppIcons.plus,
                    onPressed: () => _scheduleFirstAvailable(
                      context,
                      board,
                      selectedDate,
                      reload,
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class StaffAdminCoverScreen extends StatefulWidget {
  const StaffAdminCoverScreen({super.key, required this.shiftId});

  final String shiftId;

  @override
  State<StaffAdminCoverScreen> createState() => _StaffAdminCoverScreenState();
}

class _StaffAdminCoverScreenState extends State<StaffAdminCoverScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.adminCoverTitle.tr());
    return AppLoadView<List<AdminCoverCandidateEntity>>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminCoverCandidates>()(
          GetAdminCoverCandidatesParams(
            compoundId: compoundId,
            scheduleId: widget.shiftId,
          ),
        ),
      ),
      backRow: backRow,
      builder: (context, candidates, reload) {
        if (candidates.isEmpty) {
          return AppScaffold(
            backRow: backRow,
            body: AppStatusBody.message(
              icon: AppIcons.users,
              title: LocaleKeys.adminBackendNoCandidates.tr(),
              line: '',
            ),
          );
        }
        final safeIndex = _selectedIndex.clamp(0, candidates.length - 1);
        final selected = candidates[safeIndex];
        final selectedName = selected.name ??
            LocaleKeys.adminBackendStaffNumber
                .tr(namedArgs: {'id': '${selected.profileId}'});
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: AdminCoverBody(
              gateName: LocaleKeys.adminCoverTitle.tr(),
              when: widget.shiftId,
              initialPersonIndex: safeIndex,
              onPersonSelected: (index) =>
                  setState(() => _selectedIndex = index),
              people: [
                for (final c in candidates)
                  AppChoiceData(
                    icon: AppIcons.user,
                    title: c.name ??
                        LocaleKeys.adminBackendStaffNumber
                            .tr(namedArgs: {'id': '${c.profileId}'}),
                    line: c.isStandby
                        ? LocaleKeys.adminBackendStandby.tr()
                        : LocaleKeys.adminBackendRegular.tr(),
                  ),
              ],
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.adminCoverHint
                  .tr(namedArgs: {'name': selectedName}),
              primary: AppPrimaryButton(
                label: LocaleKeys.adminCoverSave.tr(),
                icon: AppIcons.check,
                isLoading: isBusy,
                onPressed: () => send(
                  () => serviceLocator<AssignAdminCover>()(
                    AssignAdminCoverParams(
                      scheduleId: widget.shiftId,
                      staffMemberId: selected.staffMemberId,
                    ),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                      LocaleKeys.adminBackendCoverAssigned.tr(),
                    );
                    context.pop();
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class StaffAdminAttendanceScreen extends StatefulWidget {
  const StaffAdminAttendanceScreen({super.key});

  @override
  State<StaffAdminAttendanceScreen> createState() =>
      _StaffAdminAttendanceScreenState();
}

class _StaffAdminAttendanceScreenState
    extends State<StaffAdminAttendanceScreen> {
  int _filterIndex = 0;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.adminMoreAttendance.tr());
    final today = _isoDateOf(DateTime.now());
    return AppLoadView<List<AdminAttendanceRowEntity>>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminAttendance>()(
          GetAdminAttendanceParams(compoundId: compoundId, date: today),
        ),
      ),
      backRow: backRow,
      builder: (context, rows, reload) {
        final onTimeCount = rows
            .where((r) => r.state == 'on_time' || r.state == 'present')
            .length;
        final lateCount = rows.where((r) => r.state == 'late').length;
        final absentCount = rows
            .where((r) => r.state == 'absent' || r.state == 'no_show')
            .length;
        final filtered = switch (_filterIndex) {
          1 => rows.where((r) => r.state == 'late').toList(),
          2 => rows
              .where((r) => r.state == 'absent' || r.state == 'no_show')
              .toList(),
          _ => rows,
        };
        return AppScaffold(
          backRow: backRow,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminAttendanceBody(
                filters: [
                  LocaleKeys.commonAll.tr(),
                  LocaleKeys.adminAttendanceLate.tr(),
                  LocaleKeys.adminAttendanceAbsent.tr(),
                ],
                initialFilterIndex: _filterIndex,
                onFilterSelected: (index) =>
                    setState(() => _filterIndex = index),
                facts: [
                  AppFactData(
                    number: ltrIsolate('$onTimeCount'),
                    words: LocaleKeys.adminAttendanceOnTime.tr(),
                  ),
                  AppFactData(
                    number: ltrIsolate('$lateCount'),
                    words: LocaleKeys.adminAttendanceLateWords.tr(),
                  ),
                  AppFactData(
                    number: ltrIsolate('$absentCount'),
                    words: LocaleKeys.adminAttendanceAbsentWords.tr(),
                  ),
                ],
                people: [
                  for (final row in filtered)
                    () {
                      final name = row.name ??
                          LocaleKeys.adminBackendStaffNumber
                              .tr(namedArgs: {'id': '${row.profileId}'});
                      final expectedText = row.expectedAt != null
                          ? formatClock(clockOf(row.expectedAt!))
                          : '';
                      final line = row.startedAt != null
                          ? LocaleKeys.adminAttendanceExpectedArrived.tr(
                              namedArgs: {
                                'time': expectedText,
                                'arrived': formatClock(clockOf(row.startedAt!)),
                              },
                            )
                          : LocaleKeys.adminAttendanceExpectedNoClockIn.tr(
                              namedArgs: {'time': expectedText},
                            );
                      return AdminAttendanceEntity(
                        id: row.staffMemberId,
                        letter: firstLetter(name),
                        name: name,
                        line: line,
                        isLate:
                            row.state != 'on_time' && row.state != 'present',
                      );
                    }(),
                ],
              ),
              if (filtered.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.calendarCheck,
                  title: LocaleKeys.adminBackendNoAttendance.tr(),
                  line: '',
                ),
            ],
          ),
        );
      },
    );
  }
}

class StaffAdminAuditScreen extends StatelessWidget {
  const StaffAdminAuditScreen({super.key});

  static const int _pageSize = 30;
  static const List<String?> _sections = [
    null,
    'gates',
    'security',
    'emergency',
    'maintenance',
    'residents',
    'facilities',
    'desk',
    'announcements',
    'finance',
    'admin',
    'market',
    'account',
  ];

  static List<String> _sectionLabels() => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.adminAuditGates.tr(),
        LocaleKeys.adminBackendSecuritySection.tr(),
        LocaleKeys.adminBackendEmergencySection.tr(),
        LocaleKeys.adminAuditMaintenance.tr(),
        LocaleKeys.adminAuditResidents.tr(),
        LocaleKeys.adminBackendFacilitiesSection.tr(),
        LocaleKeys.adminBackendDeskSection.tr(),
        LocaleKeys.adminBackendAnnouncementsSection.tr(),
        LocaleKeys.adminAuditFinance.tr(),
        LocaleKeys.adminBackendAdminSection.tr(),
        LocaleKeys.adminBackendMarketSection.tr(),
        LocaleKeys.adminBackendAccountSection.tr(),
      ];

  static IconData _iconForSection(String section) => switch (section) {
        'gates' => AppIcons.logIn,
        'security' => AppIcons.shield,
        'emergency' => AppIcons.heartPulse,
        'maintenance' => AppIcons.wrench,
        'residents' => AppIcons.userCheck,
        'facilities' => AppIcons.building2,
        'desk' => AppIcons.inbox,
        'announcements' => AppIcons.megaphone,
        'finance' => AppIcons.wallet,
        _ => AppIcons.fileText,
      };

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.adminMoreAudit.tr());
    final isArabic = context.locale.languageCode == 'ar';
    final labels = _sectionLabels();
    return AppLoadView<List<List<AdminAuditEntryEntity>>>(
      load: () => StaffCompound.run(
        (compoundId) => loadAll([
          for (final section in _sections)
            serviceLocator<GetAdminAuditLog>()(
              GetAdminAuditLogParams(
                compoundId: compoundId,
                section: section,
                limit: _pageSize,
              ),
            ),
        ]),
      ),
      backRow: backRow,
      builder: (context, firstPages, reload) => BlocProvider(
        create: (_) => AdminAuditCubit(),
        child: BlocBuilder<AdminAuditCubit, AdminAuditState>(
          builder: (context, audit) {
            final index = audit.sectionIndex;
            final entries = [...firstPages[index], ...audit.extraOf(index)];
            final canLoadMore = !audit.finishedSections.contains(index) &&
                entries.length >= _pageSize;
            return AppBackendAction(
              builder: (context, isBusy, send) => AppScaffold(
                backRow: backRow,
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AdminAuditBody(
                      filters: [
                        for (var i = 0; i < labels.length; i++)
                          firstPages[i].length >= _pageSize
                              ? '${labels[i]} ${ltrIsolate('$_pageSize+')}'
                              : '${labels[i]} ${ltrIsolate('${firstPages[i].length}')}',
                      ],
                      initialFilterIndex: index,
                      onFilterSelected:
                          context.read<AdminAuditCubit>().selectSection,
                      entries: [
                        for (final e in entries)
                          AdminLogEntryEntity(
                            icon: _iconForSection(e.section),
                            sentence: [
                              isArabic
                                  ? (e.actorName ?? e.actorNameEn)
                                  : (e.actorNameEn ?? e.actorName),
                              e.action,
                              isArabic
                                  ? (e.subjectName ?? e.subjectNameEn)
                                  : (e.subjectNameEn ?? e.subjectName),
                            ]
                                .whereType<String>()
                                .where((part) => part.isNotEmpty)
                                .join(' · '),
                            area: _sectionLabelOf(e.section),
                            time: e.createdAt != null
                                ? formatClock(clockOf(e.createdAt!))
                                : '',
                          ),
                      ],
                    ),
                    if (entries.isEmpty)
                      AppStatusBody.message(
                        icon: AppIcons.fileText,
                        title: LocaleKeys.adminBackendNoAudit.tr(),
                        line: '',
                      ),
                  ],
                ),
                pinned: canLoadMore
                    ? AppPinnedActions(
                        primary: AppPrimaryButton(
                          label: LocaleKeys.adminBackendLoadMore.tr(),
                          icon: AppIcons.chevronDown,
                          isLoading: isBusy,
                          onPressed: () => send<List<AdminAuditEntryEntity>>(
                            () => StaffCompound.run(
                              (compoundId) =>
                                  serviceLocator<GetAdminAuditLog>()(
                                GetAdminAuditLogParams(
                                  compoundId: compoundId,
                                  section: _sections[index],
                                  before: entries.last.id,
                                  limit: _pageSize,
                                ),
                              ),
                            ),
                            onSuccess: (nextPage) => context
                                .read<AdminAuditCubit>()
                                .addPage(index, nextPage, _pageSize),
                          ),
                        ),
                      )
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }

  static String _sectionLabelOf(String section) {
    final index = _sections.indexOf(section);
    return index <= 0 ? section : _sectionLabels()[index];
  }
}

class StaffAdminProfileScreen extends StatelessWidget {
  const StaffAdminProfileScreen({super.key, required this.memberId});

  final String memberId;

  static String _rolesLabel(List<String> keys) => [
        for (final key in keys)
          for (final role in StaffRole.values)
            if (role.path == key) role.titleKey.tr(),
      ].join('، ');

  Future<void> _editRoles(
    BuildContext context,
    AdminStaffProfileEntity profile,
    VoidCallback reload,
  ) async {
    final selected = {...profile.roles};
    final saved = await showAppFloatingSheet<bool>(
      context,
      builder: (sheetContext) => _AdminEditRolesSheetWidget(
        initialRoles: selected,
        onSave: (roles) async {
          final result = await serviceLocator<UpdateAdminStaffMember>()(
            UpdateAdminStaffMemberParams(
              staffMemberId: profile.staffMemberId,
              roleKeys: roles.toList(growable: false),
              trade: profile.trade,
              postEn: profile.postEnglish,
              postAr: profile.postArabic,
            ),
          );
          if (!sheetContext.mounted) return;
          result.fold(
            sheetContext.showFailureMessage,
            (_) {
              sheetContext
                  .showAppMessage(LocaleKeys.adminBackendStaffUpdated.tr());
              Navigator.of(sheetContext).pop(true);
            },
          );
        },
      ),
    );
    if (saved == true) reload();
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.adminProfileTitle.tr());
    final isArabic = context.locale.languageCode == 'ar';
    return AppLoadView<AdminStaffProfileEntity>(
      load: () => serviceLocator<GetAdminStaffProfile>()(memberId),
      backRow: backRow,
      builder: (context, profile, reload) {
        final post = isArabic
            ? (profile.postArabic ?? profile.postEnglish)
            : (profile.postEnglish ?? profile.postArabic);
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: AdminProfileBody(
              letter: firstLetter(profile.name),
              name: profile.name,
              role: _rolesLabel(profile.roles),
              isOnShift: profile.status == 'active',
              facts: [
                if (profile.status != null)
                  AppInfoLineData(
                    icon: AppIcons.shield,
                    label: LocaleKeys.adminBackendStatusLabel.tr(),
                    value: profile.status!,
                  ),
                if (post != null)
                  AppInfoLineData(
                    icon: AppIcons.mapPin,
                    label: LocaleKeys.adminBackendPostLabel.tr(),
                    value: post,
                  ),
                if (profile.trade != null)
                  AppInfoLineData(
                    icon: AppIcons.wrench,
                    label: LocaleKeys.adminBackendTradeLabel.tr(),
                    value: profile.trade!,
                  ),
                if (profile.shiftsThisWeek.isNotEmpty)
                  AppInfoLineData(
                    icon: AppIcons.clock,
                    label: LocaleKeys.adminProfileShift.tr(),
                    value: [
                      for (final s in profile.shiftsThisWeek.take(3))
                        '${s.workDate} (${s.period})',
                    ].join(' · '),
                  ),
                if (profile.maskedNationalId != null)
                  AppInfoLineData(
                    icon: AppIcons.idCard,
                    label: LocaleKeys.adminProfileNationalId.tr(),
                    value: ltrIsolate(profile.maskedNationalId!),
                  ),
                if (profile.phone != null)
                  AppInfoLineData(
                    icon: AppIcons.phone,
                    label: LocaleKeys.adminProfilePhone.tr(),
                    value: formatPhone(profile.phone!),
                  ),
              ],
            ),
            pinned: AppPinnedActions(
              secondary: AppSecondaryButton(
                label: LocaleKeys.adminProfileStop.tr(),
                icon: AppIcons.ban,
                onPressed: isBusy
                    ? null
                    : () async {
                        final confirmed = await showAppConfirmSheet(
                          context,
                          icon: AppIcons.ban,
                          title: LocaleKeys.adminProfileStopTitle
                              .tr(namedArgs: {'name': profile.name}),
                          message: LocaleKeys.adminProfileStopLine.tr(),
                          confirmLabel: LocaleKeys.adminProfileStop.tr(),
                          confirmIcon: AppIcons.ban,
                          cancelLabel: LocaleKeys.commonBack.tr(),
                        );
                        if (!confirmed || !context.mounted) return;
                        await send(
                          () => serviceLocator<SetAdminStaffStatus>()(
                            SetAdminStaffStatusParams(
                              staffMemberId: profile.staffMemberId,
                              status: 'suspended',
                            ),
                          ),
                          onSuccess: (_) {
                            context.showAppMessage(
                              LocaleKeys.adminBackendStaffSuspended.tr(),
                            );
                            context.go(AdminRoutes.staff);
                          },
                        );
                      },
              ),
              primary: AppPrimaryButton(
                label: LocaleKeys.adminProfileEditRole.tr(),
                icon: AppIcons.userCog,
                isLoading: isBusy,
                onPressed: () => _editRoles(context, profile, reload),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AdminEditRolesSheetWidget extends StatefulWidget {
  const _AdminEditRolesSheetWidget({
    required this.initialRoles,
    required this.onSave,
  });

  final Set<String> initialRoles;
  final Future<void> Function(Set<String> roles) onSave;

  @override
  State<_AdminEditRolesSheetWidget> createState() =>
      _AdminEditRolesSheetWidgetState();
}

class _AdminEditRolesSheetWidgetState
    extends State<_AdminEditRolesSheetWidget> {
  late final Set<String> _roles = {...widget.initialRoles};
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final role in StaffRole.values) ...[
          AppSelectableToggleRow(
            title: role.titleKey.tr(),
            initialValue: _roles.contains(role.path),
            onChanged: (enabled) => setState(() {
              if (enabled) {
                _roles.add(role.path);
              } else {
                _roles.remove(role.path);
              }
            }),
          ),
          Gap.h8,
        ],
        Gap.h12,
        AppPrimaryButton(
          label: LocaleKeys.adminBackendSaveRoles.tr(),
          icon: AppIcons.check,
          isLoading: _saving,
          onPressed: _roles.isEmpty
              ? null
              : () async {
                  setState(() => _saving = true);
                  await widget.onSave(_roles);
                  if (mounted) setState(() => _saving = false);
                },
        ),
      ],
    );
  }
}

class StaffAdminOverviewScreen extends StatelessWidget {
  const StaffAdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<AdminOverviewEntity>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminOverview>()(compoundId),
      ),
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, overview, reload) => AppScaffold(
        surface: AppSurface.dark,
        hasTabBar: true,
        extendsBehindStatusBar: true,
        body: AdminOverviewBody(
          staffName: StaffCompound.nameOr(
            LocaleKeys.rolesAdminStaff.tr(),
            languageCode: context.locale.languageCode,
          ),
          roleLine: LocaleKeys.commonRoleLine.tr(
            namedArgs: {
              'role': LocaleKeys.rolesAdminTitle.tr(),
              'post': LocaleKeys.rolesAdminPost.tr(),
            },
          ),
          entriesToday: overview.entriesToday,
          openTasks: overview.openTasks,
          decisions: [
            for (final item in overview.needsDecision)
              AdminDecisionEntity(
                id: item.id,
                kind: item.kind.contains('shift') || item.kind.contains('cover')
                    ? AdminDecisionKind.uncoveredShift
                    : AdminDecisionKind.absence,
                icon: item.kind.contains('shift') || item.kind.contains('cover')
                    ? AppIcons.shieldAlert
                    : AppIcons.userX,
                title: item.title,
                line: item.line,
              ),
          ],
          facts: [
            AppFactData(
              number: ltrIsolate('${overview.openIncidents}'),
              words: LocaleKeys.adminOverviewOpenIncidents.tr(),
            ),
            AppFactData(
              number: ltrIsolate('${overview.guardsOnDuty}'),
              words: LocaleKeys.adminOverviewGuardsOnDuty.tr(
                namedArgs: {'total': ltrIsolate('${overview.guardsOnDuty}')},
              ),
            ),
            AppFactData(
              number: ltrIsolate('${overview.collectionPercent}%'),
              words: LocaleKeys.adminOverviewCollection.tr(),
            ),
          ],
          onDecisionPressed: (decision) => context.push(
            switch (decision.kind) {
              AdminDecisionKind.absence => AdminRoutes.overviewAttendance,
              AdminDecisionKind.uncoveredShift =>
                AdminRoutes.overviewCover(decision.id),
            },
          ),
        ),
      ),
    );
  }
}

class StaffAdminRolesScreen extends StatelessWidget {
  const StaffAdminRolesScreen({super.key});

  static IconData _iconOf(String key) {
    for (final role in StaffRole.values) {
      if (role.path == key) return role.icon;
    }
    return AppIcons.shield;
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.adminMoreRoles.tr());
    final isArabic = context.locale.languageCode == 'ar';
    return AppLoadView<AdminRolesDirectoryEntity>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminRoles>()(compoundId),
      ),
      backRow: backRow,
      builder: (context, directory, reload) => AppScaffold(
        backRow: backRow,
        body: AdminRolesBody(
          countLine: LocaleKeys.adminRolesCount.tr(
            namedArgs: {'count': ltrIsolate('${directory.roles.length}')},
          ),
          roles: [
            for (final role in directory.roles)
              AdminRoleEntity(
                id: role.key,
                icon: _iconOf(role.key),
                name: isArabic
                    ? (role.titleAr.isEmpty ? role.titleEn : role.titleAr)
                    : (role.titleEn.isEmpty ? role.titleAr : role.titleEn),
                people: role.staffCount == 1
                    ? LocaleKeys.adminRolesOnePerson.tr()
                    : role.staffCount == 2
                        ? LocaleKeys.adminRolesTwoPeople.tr()
                        : LocaleKeys.adminRolesPeople.tr(
                            namedArgs: {
                              'count': ltrIsolate('${role.staffCount}'),
                            },
                          ),
              ),
          ],
          onRolePressed: (role) => context.push(AdminRoutes.role(role.id)),
        ),
      ),
    );
  }
}

class StaffAdminRoleScreen extends StatelessWidget {
  const StaffAdminRoleScreen({super.key, required this.roleId});

  final String roleId;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return AppLoadView<AdminRolesDirectoryEntity>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminRoles>()(compoundId),
      ),
      backRow: AppBackRow(title: LocaleKeys.adminMoreRoles.tr()),
      builder: (context, directory, reload) {
        final matching = directory.roles.where((r) => r.key == roleId);
        final role = matching.isNotEmpty ? matching.first : null;
        final roleTitle = role == null
            ? roleId
            : (isArabic
                ? (role.titleAr.isEmpty ? role.titleEn : role.titleAr)
                : (role.titleEn.isEmpty ? role.titleAr : role.titleEn));
        final permLabels = {
          for (final p in directory.permissions)
            p.code: isArabic
                ? (p.titleAr.isEmpty ? p.titleEn : p.titleAr)
                : (p.titleEn.isEmpty ? p.titleAr : p.titleEn),
        };
        final codes = role?.permissionCodes ?? const <String>[];
        return AppScaffold(
          backRow: AppBackRow(title: roleTitle),
          body: AdminRoleBody(
            permissions: [
              for (final code in codes) permLabels[code] ?? code,
            ],
          ),
        );
      },
    );
  }
}

class StaffAdminSettingsScreen extends StatelessWidget {
  const StaffAdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<AdminSettingsEntity>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminSettings>()(compoundId),
      ),
      hasTabBar: true,
      builder: (context, settings, reload) => AppScaffold(
        hasTabBar: true,
        body: AdminSettingsBody(
          subtitle: LocaleKeys.adminSettingsSubtitle
              .tr(namedArgs: {'compound': LocaleKeys.rolesAdminPost.tr()}),
          settings: [
            AdminSettingEntity(
              kind: AdminSettingKind.facilities,
              icon: AppIcons.building2,
              title: LocaleKeys.adminSettingsFacilities.tr(),
              line: LocaleKeys.adminBackendBookingHorizon.tr(
                namedArgs: {
                  'days': ltrIsolate('${settings.bookingHorizonDays}'),
                  'limit': ltrIsolate('${settings.bookingsPerUnitWeek}'),
                },
              ),
            ),
            AdminSettingEntity(
              kind: AdminSettingKind.fees,
              icon: AppIcons.receipt,
              title: LocaleKeys.adminSettingsFees.tr(),
              line: LocaleKeys.adminBackendFeeRatesCount.tr(
                namedArgs: {
                  'count': ltrIsolate('${settings.feeRates.length}'),
                },
              ),
            ),
            AdminSettingEntity(
              kind: AdminSettingKind.policy,
              icon: AppIcons.undo2,
              title: LocaleKeys.adminSettingsPolicy.tr(),
              line: LocaleKeys.adminBackendCancellationWindow.tr(
                namedArgs: {
                  'hours':
                      ltrIsolate('${settings.cancellationFreeWindowHours}'),
                },
              ),
            ),
            AdminSettingEntity(
              kind: AdminSettingKind.subscription,
              icon: AppIcons.badgeCheck,
              title: LocaleKeys.adminSettingsSubscription.tr(),
              line: LocaleKeys.adminBackendReadOnlySettings.tr(),
            ),
          ],
          onSettingPressed: (setting) {
            switch (setting.kind) {
              case AdminSettingKind.policy:
                context.push(AdminRoutes.policy);
              case AdminSettingKind.subscription:
                context.push(AdminRoutes.subscription);
              case AdminSettingKind.gates:
              case AdminSettingKind.facilities:
              case AdminSettingKind.fees:
              case AdminSettingKind.visitorRules:
                context.showAppMessage(
                  LocaleKeys.adminBackendReadOnlySettings.tr(),
                );
            }
          },
        ),
      ),
    );
  }
}

/// «الموظفون» with a backend (`staff_list`), by group.
class StaffAdminStaffScreen extends StatelessWidget {
  const StaffAdminStaffScreen({super.key});

  static const List<String?> _groups = [
    null,
    'security',
    'maintenance',
    'offices',
  ];
  static String _rolesOf(StaffDirectoryEntity member) => [
        for (final key in member.roles)
          for (final role in StaffRole.values)
            if (role.path == key) role.titleKey.tr(),
      ].join('، ');

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<List<StaffDirectoryEntity>>>(
      load: () => StaffCompound.run(
        (compoundId) => loadAll([
          for (final group in _groups)
            serviceLocator<GetStaffDirectory>()(
              GetStaffDirectoryParams(compoundId: compoundId, group: group),
            ),
        ]),
      ),
      hasTabBar: true,
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final staff = lists[filterIndex];
            final labels = [
              LocaleKeys.commonAll.tr(),
              LocaleKeys.adminStaffSecurity.tr(),
              LocaleKeys.adminStaffMaintenance.tr(),
              LocaleKeys.adminStaffOffices.tr(),
            ];
            return AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminStaffBody(
                    subtitle: LocaleKeys.adminStaffSubtitle.tr(namedArgs: {
                      'count': ltrIsolate('${lists.first.length}'),
                      'compound': LocaleKeys.rolesAdminPost.tr(),
                    }),
                    filters: [
                      for (var i = 0; i < labels.length; i++)
                        '${labels[i]} ${ltrIsolate('${lists[i].length}')}',
                    ],
                    initialFilterIndex: filterIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    members: [
                      for (final member in staff)
                        AdminStaffMemberEntity(
                          id: member.staffMemberId,
                          letter: firstLetter(member.name),
                          name: member.name,
                          role: _rolesOf(member),
                          isOnShift: member.isOnDuty,
                        ),
                    ],
                    onMemberPressed: (member) async {
                      await context.push(AdminRoutes.profile(member.id));
                      await reload();
                    },
                    onAddPressed: () async {
                      await context.push(AdminRoutes.add);
                      await reload();
                    },
                  ),
                  if (staff.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.users,
                      title: LocaleKeys.adminBackendNoStaff.tr(),
                      line: '',
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class AdminAddStaffBody extends StatelessWidget {
  const AdminAddStaffBody({
    super.key,
    required this.name,
    required this.phone,
    required this.nationalId,
    required this.isFrontCaptured,
    required this.isBackCaptured,
    this.onFrontPressed,
    this.onBackPressed,
  });

  final String name;
  final String phone;
  final String nationalId;
  final bool isFrontCaptured;
  final bool isBackCaptured;
  final VoidCallback? onFrontPressed;
  final VoidCallback? onBackPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                    label: LocaleKeys.adminAddStaffName.tr(),
                    icon: AppIcons.user,
                    initialValue: name),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.adminAddStaffPhone.tr(),
                  icon: AppIcons.phone,
                  initialValue: phone,
                  keyboardType: TextInputType.phone,
                  isLeftToRight: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11)
                  ],
                ),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.adminAddStaffNationalId.tr(),
                  icon: AppIcons.idCard,
                  initialValue: nationalId,
                  keyboardType: TextInputType.number,
                  isLeftToRight: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(14)
                  ],
                ),
              ],
            ),
          ),
          Gap.h12,
          AdminAddStaffIdPhotoCardWidget(
            isFrontCaptured: isFrontCaptured,
            isBackCaptured: isBackCaptured,
            onFrontPressed: onFrontPressed,
            onBackPressed: onBackPressed,
          ),
        ],
      ),
    );
  }
}

class AdminAddStaffIdPhotoCardWidget extends StatelessWidget {
  const AdminAddStaffIdPhotoCardWidget({
    super.key,
    required this.isFrontCaptured,
    required this.isBackCaptured,
    this.onFrontPressed,
    this.onBackPressed,
  });

  final bool isFrontCaptured;
  final bool isBackCaptured;
  final VoidCallback? onFrontPressed;
  final VoidCallback? onBackPressed;

  String _status(bool isCaptured) => isCaptured
      ? LocaleKeys.adminAddStaffCaptured.tr()
      : LocaleKeys.adminAddStaffNotCaptured.tr();

  @override
  Widget build(BuildContext context) {
    final viewLabel = LocaleKeys.commonView.tr();
    final captureLabel = LocaleKeys.commonCapture.tr();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.adminAddStaffIdPhoto.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppDocumentRow(
            icon: AppIcons.idCard,
            name: LocaleKeys.adminAddStaffIdFront.tr(),
            status: _status(isFrontCaptured),
            isAttached: isFrontCaptured,
            viewLabel: viewLabel,
            captureLabel: captureLabel,
            onView: onFrontPressed ?? () {},
            onCapture: onFrontPressed ?? () {},
          ),
          Gap.h4,
          AppDocumentRow(
            icon: AppIcons.idCard,
            name: LocaleKeys.adminAddStaffIdBack.tr(),
            status: _status(isBackCaptured),
            isAttached: isBackCaptured,
            viewLabel: viewLabel,
            captureLabel: captureLabel,
            onView: onBackPressed ?? () {},
            onCapture: onBackPressed ?? () {},
          ),
        ],
      ),
    );
  }
}

class AdminAddStaffRoleBody extends StatelessWidget {
  const AdminAddStaffRoleBody(
      {super.key,
      required this.name,
      required this.role,
      required this.placeShift});

  final String name;
  final String role;
  final String placeShift;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(
              title: name, line: LocaleKeys.adminAddStaffRegistered.tr()),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                    label: LocaleKeys.adminAddStaffRole.tr(),
                    icon: AppIcons.briefcase,
                    initialValue: role),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.adminAddStaffPlaceShift.tr(),
                  icon: AppIcons.mapPin,
                  initialValue: placeShift,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AdminAttendanceBody extends StatelessWidget {
  const AdminAttendanceBody({
    super.key,
    required this.filters,
    required this.facts,
    required this.people,
    this.initialFilterIndex = 0,
    this.onFilterSelected,
  });

  final List<String> filters;
  final List<AppFactData> facts;
  final List<AdminAttendanceEntity> people;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
          labels: filters,
          initialIndex: initialFilterIndex,
          onSelected: onFilterSelected,
        ),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(child: AppFactList(facts: facts)),
              Gap.h12,
              AppSpacedColumn(
                children: [
                  for (final person in people)
                    AppListRowCard(
                      letter: person.letter,
                      title: person.name,
                      subtitle: person.line,
                      trailing: AppStatusChip(
                        icon: person.isLate
                            ? AppIcons.clockAlert
                            : AppIcons.circleCheck,
                        label: person.isLate
                            ? LocaleKeys.adminAttendanceLate.tr()
                            : LocaleKeys.adminAttendanceOnTimeChip.tr(),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AdminAuditBody extends StatelessWidget {
  const AdminAuditBody({
    super.key,
    required this.filters,
    required this.entries,
    this.initialFilterIndex = 0,
    this.onFilterSelected,
  });

  final List<String> filters;
  final List<AdminLogEntryEntity> entries;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
          labels: filters,
          initialIndex: initialFilterIndex,
          onSelected: onFilterSelected,
        ),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final entry in entries)
                AppListRowCard(
                  icon: entry.icon,
                  title: entry.sentence,
                  subtitle: entry.area,
                  trailing: AdminLogTimeWidget(time: entry.time),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class AdminLogTimeWidget extends StatelessWidget {
  const AdminLogTimeWidget({super.key, required this.time});

  final String time;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.logTimeColumn,
      child: Text(
        time,
        textAlign: TextAlign.end,
        maxLines: 1,
        softWrap: false,
        style: AppTextStyles.secondary.tint(context.palette.textSecondary),
      ),
    );
  }
}

class AdminCoverBody extends StatelessWidget {
  const AdminCoverBody({
    super.key,
    required this.gateName,
    required this.when,
    required this.people,
    this.initialPersonIndex = 0,
    this.onPersonSelected,
  });

  final String gateName;
  final String when;
  final List<AppChoiceData> people;
  final int initialPersonIndex;
  final ValueChanged<int>? onPersonSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(
            chip: AppStatusChip(
                icon: AppIcons.shieldAlert,
                label: LocaleKeys.adminShiftsUnguarded.tr()),
            title: gateName,
            line: when,
          ),
          Gap.h24,
          Text(LocaleKeys.adminCoverAvailable.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
            options: people,
            initialIndex: initialPersonIndex,
            onSelected: onPersonSelected,
          ),
        ],
      ),
    );
  }
}

class AdminMoreBody extends StatelessWidget {
  const AdminMoreBody({
    super.key,
    required this.rolesCount,
    this.onShiftsPressed,
    this.onAttendancePressed,
    this.onRolesPressed,
    this.onAuditPressed,
    this.onSignOutPressed,
  });

  final int rolesCount;
  final VoidCallback? onShiftsPressed;
  final VoidCallback? onAttendancePressed;
  final VoidCallback? onRolesPressed;
  final VoidCallback? onAuditPressed;
  final VoidCallback? onSignOutPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(title: LocaleKeys.commonMore.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSpacedColumn(
                children: [
                  AppListRowCard(
                    icon: AppIcons.calendarClock,
                    title: LocaleKeys.adminMoreShifts.tr(),
                    subtitle: LocaleKeys.adminMoreShiftsLine.tr(),
                    onTap: onShiftsPressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.userCheck,
                    title: LocaleKeys.adminMoreAttendance.tr(),
                    subtitle: LocaleKeys.adminMoreAttendanceLine.tr(),
                    onTap: onAttendancePressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.shield,
                    title: LocaleKeys.adminMoreRoles.tr(),
                    subtitle: LocaleKeys.adminMoreRolesLine
                        .tr(namedArgs: {'count': '$rolesCount'}),
                    onTap: onRolesPressed,
                  ),
                  AppListRowCard(
                    icon: AppIcons.scrollText,
                    title: LocaleKeys.adminMoreAudit.tr(),
                    subtitle: LocaleKeys.adminMoreAuditLine.tr(),
                    onTap: onAuditPressed,
                  ),
                ],
              ),
              Gap.h24,
              AppSecondaryButton(
                label: LocaleKeys.commonSignOut.tr(),
                icon: AppIcons.logOut,
                onPressed: onSignOutPressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AdminOverviewBody extends StatelessWidget {
  const AdminOverviewBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.entriesToday,
    required this.openTasks,
    required this.decisions,
    required this.facts,
    this.onDecisionPressed,
  });

  final String staffName;
  final String roleLine;
  final int entriesToday;
  final int openTasks;
  final List<AdminDecisionEntity> decisions;
  final List<AppFactData> facts;
  final ValueChanged<AdminDecisionEntity>? onDecisionPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTopSheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppHomeHeader(
                letter: firstLetter(staffName),
                greeting: LocaleKeys.commonGoodMorning
                    .tr(namedArgs: {'name': staffName.split(' ').first}),
                line: roleLine,
                onNotificationsPressed: () {},
              ),
              Gap.h24,
              AppLimeTilePair(
                startTile: AppLimeTile(
                    number: '$entriesToday',
                    label: LocaleKeys.adminOverviewEntriesToday.tr()),
                endTile: AppLimeTile(
                    number: '$openTasks',
                    label: LocaleKeys.adminOverviewOpenTasks.tr()),
              ),
            ],
          ),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(
                  title: LocaleKeys.adminOverviewNeedsDecision.tr()),
              AppSpacedColumn(
                children: [
                  for (final decision in decisions)
                    AppListRowCard(
                      icon: decision.icon,
                      title: decision.title,
                      subtitle: decision.line,
                      onTap: onDecisionPressed == null
                          ? null
                          : () => onDecisionPressed!(decision),
                    ),
                ],
              ),
              AppSectionHeader(title: LocaleKeys.adminOverviewToday.tr()),
              AppCard(child: AppFactList(facts: facts)),
            ],
          ),
        ),
      ],
    );
  }
}

class AdminPolicyBody extends StatelessWidget {
  const AdminPolicyBody({
    super.key,
    required this.limits,
    required this.initialLimitIndex,
    required this.impactLine,
  });

  final List<String> limits;
  final int initialLimitIndex;
  final String impactLine;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(LocaleKeys.adminPolicyFullRefund.tr(),
                    style: AppTextStyles.label
                        .tint(context.palette.textSecondary)),
                Gap.h8,
                AppSelectableSegmentedControl(
                    labels: limits,
                    initialIndex: initialLimitIndex,
                    isOnCard: true),
                Gap.h16,
                AppSelectableToggleRow(
                  title: LocaleKeys.adminPolicyAllowException.tr(),
                  line: LocaleKeys.adminPolicyAllowExceptionLine.tr(),
                  initialValue: true,
                ),
              ],
            ),
          ),
          Gap.h12,
          AppDarkInfoCard(
              icon: AppIcons.info,
              title: LocaleKeys.adminPolicyImpact.tr(),
              line: impactLine),
        ],
      ),
    );
  }
}

class AdminProfileBody extends StatelessWidget {
  const AdminProfileBody({
    super.key,
    required this.letter,
    required this.name,
    required this.role,
    required this.isOnShift,
    required this.facts,
  });

  final String letter;
  final String name;
  final String role;
  final bool isOnShift;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPersonHeroCard(
            letter: letter,
            name: name,
            line: role,
            chip: AdminShiftChipWidget(isOnShift: isOnShift),
          ),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}

class AdminRoleBody extends StatelessWidget {
  const AdminRoleBody({super.key, required this.permissions});

  final List<String> permissions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(LocaleKeys.adminRolesCanDo.tr(),
                style: AppTextStyles.label.tint(context.palette.textSecondary)),
            for (final permission in permissions) ...[
              Gap.h8,
              AppSelectableToggleRow(title: permission, initialValue: true),
            ],
          ],
        ),
      ),
    );
  }
}

class AdminRolesBody extends StatelessWidget {
  const AdminRolesBody(
      {super.key,
      required this.countLine,
      required this.roles,
      this.onRolePressed});

  final String countLine;
  final List<AdminRoleEntity> roles;
  final ValueChanged<AdminRoleEntity>? onRolePressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(countLine,
              style:
                  AppTextStyles.secondary.tint(context.palette.textSecondary)),
          Gap.h12,
          AppSpacedColumn(
            children: [
              for (final role in roles)
                AppListRowCard(
                  icon: role.icon,
                  title: role.name,
                  subtitle: role.people,
                  onTap:
                      onRolePressed == null ? null : () => onRolePressed!(role),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class AdminSettingsBody extends StatelessWidget {
  const AdminSettingsBody(
      {super.key,
      required this.subtitle,
      required this.settings,
      this.onSettingPressed});

  final String subtitle;
  final List<AdminSettingEntity> settings;
  final ValueChanged<AdminSettingEntity>? onSettingPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.adminSettingsTitle.tr(), subtitle: subtitle),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final setting in settings)
                AppListRowCard(
                  icon: setting.icon,
                  title: setting.title,
                  subtitle: setting.line,
                  onTap: onSettingPressed == null
                      ? null
                      : () => onSettingPressed!(setting),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class AdminGateShiftsCardWidget extends StatelessWidget {
  const AdminGateShiftsCardWidget(
      {super.key, required this.gate, this.onCoverPressed});

  final AdminGateShiftsEntity gate;
  final VoidCallback? onCoverPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final unguarded = LocaleKeys.adminShiftsUnguarded.tr();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(AppIcons.doorOpen,
                  size: AppSizes.iconInCircle, color: palette.iconPlain),
              Gap.w8,
              Expanded(
                  child: Text(gate.gateName,
                      style: AppTextStyles.rowTitle.tint(palette.text))),
            ],
          ),
          Gap.h8,
          AppInfoList(
            lines: [
              AppInfoLineData(
                  icon: AppIcons.sun,
                  label: LocaleKeys.adminShiftsMorning.tr(),
                  value: gate.morning),
              AppInfoLineData(
                  icon: AppIcons.sunset,
                  label: LocaleKeys.adminShiftsEvening.tr(),
                  value: gate.evening),
              AppInfoLineData(
                icon: AppIcons.moon,
                label: LocaleKeys.adminShiftsNight.tr(),
                value: gate.night ?? unguarded,
                trailing: gate.night == null
                    ? AdminUncoveredShiftWidget(onCoverPressed: onCoverPressed)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AdminShiftsBody extends StatelessWidget {
  const AdminShiftsBody({
    super.key,
    required this.days,
    required this.gates,
    this.initialDayIndex = 0,
    this.onDaySelected,
    this.onCoverPressed,
  });

  final List<String> days;
  final List<AdminGateShiftsEntity> gates;
  final int initialDayIndex;
  final ValueChanged<int>? onDaySelected;
  final ValueChanged<AdminGateShiftsEntity>? onCoverPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
          labels: days,
          initialIndex: initialDayIndex,
          onSelected: onDaySelected,
        ),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < gates.length; i++) ...[
                if (i > 0) Gap.h12,
                AdminGateShiftsCardWidget(
                  gate: gates[i],
                  onCoverPressed: onCoverPressed == null
                      ? null
                      : () => onCoverPressed!(gates[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class AdminUncoveredShiftWidget extends StatelessWidget {
  const AdminUncoveredShiftWidget({super.key, this.onCoverPressed});

  final VoidCallback? onCoverPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(LocaleKeys.adminShiftsUnguarded.tr(),
            style: AppTextStyles.secondary.tint(context.palette.textSecondary)),
        Gap.w8,
        AppSmallPillButton(
          label: LocaleKeys.adminShiftsCover.tr(),
          icon: AppIcons.userPlus,
          isFilled: true,
          height: AppSizes.documentPill,
          onPressed: onCoverPressed ?? () {},
        ),
      ],
    );
  }
}

class AdminShiftChipWidget extends StatelessWidget {
  const AdminShiftChipWidget({super.key, required this.isOnShift});

  final bool isOnShift;

  @override
  Widget build(BuildContext context) {
    return AppStatusChip(
      icon: isOnShift ? AppIcons.circleCheck : AppIcons.moon,
      label: isOnShift
          ? LocaleKeys.adminStaffOnShift.tr()
          : LocaleKeys.adminStaffOffShift.tr(),
    );
  }
}

class AdminStaffBody extends StatelessWidget {
  const AdminStaffBody({
    super.key,
    required this.subtitle,
    required this.filters,
    required this.members,
    this.onMemberPressed,
    this.onAddPressed,
    this.initialFilterIndex = 0,
    this.onFilterSelected,
  });

  final String subtitle;
  final List<String> filters;
  final List<AdminStaffMemberEntity> members;
  final ValueChanged<AdminStaffMemberEntity>? onMemberPressed;
  final VoidCallback? onAddPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.adminStaffTitle.tr(), subtitle: subtitle),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSpacedColumn(
                children: [
                  for (final member in members)
                    AppListRowCard(
                      letter: member.letter,
                      title: member.name,
                      subtitle: member.role,
                      trailing:
                          AdminShiftChipWidget(isOnShift: member.isOnShift),
                      onTap: onMemberPressed == null
                          ? null
                          : () => onMemberPressed!(member),
                    ),
                ],
              ),
              Gap.h12,
              AppSecondaryButton(
                  label: LocaleKeys.adminStaffAdd.tr(),
                  icon: AppIcons.userPlus,
                  onPressed: onAddPressed),
            ],
          ),
        ),
      ],
    );
  }
}

class AdminSubscriptionBody extends StatelessWidget {
  const AdminSubscriptionBody({
    super.key,
    required this.units,
    required this.ofPlan,
    required this.facts,
    required this.limitLine,
  });

  final String units;
  final String ofPlan;
  final List<AppInfoLineData> facts;
  final String limitLine;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(
            chip: AppStatusChip(
                icon: AppIcons.badgeCheck,
                label: LocaleKeys.adminSubscriptionActive.tr()),
            title: units,
            line: ofPlan,
          ),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
          Gap.h12,
          AppDarkInfoCard(
              icon: AppIcons.info,
              title: LocaleKeys.adminSubscriptionNearLimit.tr(),
              line: limitLine),
        ],
      ),
    );
  }
}
