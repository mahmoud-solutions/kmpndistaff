import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import 'data/datasources/admin_remote_data_source.dart';
import 'data/datasources/admin_remote_data_source_impl.dart';
import 'data/repositories/admin_repository_impl.dart';
import 'domain/repositories/admin_repository.dart';
import 'domain/usecases/get_staff_directory.dart';
import 'domain/usecases/get_admin_overview.dart';
import 'domain/usecases/get_admin_roles.dart';
import 'domain/usecases/get_admin_settings.dart';
import 'domain/usecases/get_admin_shift_board.dart';
import 'domain/usecases/schedule_admin_shift.dart';
import 'domain/usecases/get_admin_cover_candidates.dart';
import 'domain/usecases/assign_admin_cover.dart';
import 'domain/usecases/get_admin_attendance.dart';
import 'domain/usecases/get_admin_audit_log.dart';
import 'domain/usecases/get_admin_staff_profile.dart';
import 'domain/usecases/update_admin_staff_member.dart';
import 'domain/usecases/set_admin_staff_status.dart';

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
