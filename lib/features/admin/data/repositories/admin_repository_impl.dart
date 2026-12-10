import '../../../../core/result/result.dart';
import '../../domain/entities/admin_backend_entities.dart';
import '../../domain/entities/staff_directory_entity.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_remote_data_source.dart';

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
