import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import 'data/datasources/security_remote_data_source.dart';
import 'data/datasources/security_remote_data_source_impl.dart';
import 'data/repositories/security_repository_impl.dart';
import 'domain/repositories/security_repository.dart';
import 'domain/usecases/get_gates_status.dart';
import 'domain/usecases/get_security_summary.dart';
import 'domain/usecases/get_guards_now.dart';
import 'domain/usecases/get_handovers.dart';
import 'domain/usecases/mark_handover_read.dart';
import 'domain/usecases/close_incident.dart';
import 'domain/usecases/get_security_patrol_overview.dart';
import 'domain/usecases/get_security_patrol_detail.dart';
import 'domain/usecases/report_security_incident.dart';

/// Everything the Security feature needs, created on first use.
void registerSecurityFeature() {
  serviceLocator
    ..registerLazySingleton<SecurityRemoteDataSource>(
      () => SecurityRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<SecurityRepository>(
      () => SecurityRepositoryImpl(serviceLocator<SecurityRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetGatesStatus(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetSecuritySummary(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetGuardsNow(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetHandovers(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => MarkHandoverRead(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => CloseIncident(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetSecurityPatrolOverview(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetSecurityPatrolDetail(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => ReportSecurityIncident(serviceLocator<SecurityRepository>()));
}
