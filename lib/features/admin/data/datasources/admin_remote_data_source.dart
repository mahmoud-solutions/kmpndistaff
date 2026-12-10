import '../../domain/entities/admin_backend_entities.dart';
import '../../domain/entities/staff_directory_entity.dart';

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
