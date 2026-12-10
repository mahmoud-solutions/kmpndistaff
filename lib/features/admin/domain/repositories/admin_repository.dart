import '../../../../core/result/result.dart';
import '../entities/admin_backend_entities.dart';
import '../entities/staff_directory_entity.dart';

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
