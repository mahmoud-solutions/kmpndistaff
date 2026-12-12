import '../../core/di/service_locator.dart';
import '../../core/network/edge_function_client.dart';
import '../../core/network/rpc_client.dart';
import '../../core/network/storage_files.dart';
import 'data/datasources/gate_remote_data_source.dart';
import 'data/datasources/gate_remote_data_source_impl.dart';
import 'data/repositories/gate_repository_impl.dart';
import 'domain/repositories/gate_repository.dart';
import 'domain/usecases/scan_pass_token.dart';
import 'domain/usecases/check_pass_code.dart';
import 'domain/usecases/check_plate.dart';
import 'domain/usecases/admit_scanned_entry.dart';
import 'domain/usecases/refuse_scanned_entry.dart';
import 'domain/usecases/get_expected_arrivals.dart';
import 'domain/usecases/get_expected_couriers.dart';
import 'domain/usecases/record_courier_exit.dart';
import 'domain/usecases/get_inside_now.dart';
import 'domain/usecases/get_inside_now_counts.dart';
import 'domain/usecases/get_gate_log.dart';
import 'domain/usecases/search_residents.dart';
import 'domain/usecases/request_walkin.dart';
import 'domain/usecases/get_pending_walkins.dart';
import 'domain/usecases/get_recent_walkin_visitors.dart';
import 'domain/usecases/admit_walkin.dart';
import 'domain/usecases/cancel_walkin.dart';
import 'domain/usecases/log_walkin_no_answer.dart';
import 'domain/usecases/get_recent_plates.dart';
import 'domain/usecases/get_active_emergency.dart';
import 'domain/usecases/acknowledge_emergency.dart';
import 'domain/usecases/log_emergency_vehicle.dart';
import 'domain/usecases/confirm_sos_gate_opened.dart';
import 'domain/usecases/report_incident.dart';
import 'domain/usecases/scan_patrol_point.dart';
import 'domain/usecases/start_patrol.dart';

/// Everything the Gate feature needs, created on first use.
void registerGateFeature() {
  serviceLocator
    ..registerLazySingleton<GateRemoteDataSource>(
      () => GateRemoteDataSourceImpl(
          serviceLocator<RpcClient>(),
          serviceLocator<EdgeFunctionClient>(),
          serviceLocator<StorageFiles>()),
    )
    ..registerLazySingleton<GateRepository>(
      () => GateRepositoryImpl(serviceLocator<GateRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => ScanPassToken(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => CheckPassCode(serviceLocator<GateRepository>()))
    ..registerLazySingleton(() => CheckPlate(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => AdmitScannedEntry(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => RefuseScannedEntry(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetExpectedArrivals(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetInsideNow(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetInsideNowCounts(serviceLocator<GateRepository>()))
    ..registerLazySingleton(() => GetGateLog(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => SearchResidents(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => RequestWalkin(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetPendingWalkins(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetRecentWalkinVisitors(serviceLocator<GateRepository>()))
    ..registerLazySingleton(() => AdmitWalkin(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => CancelWalkin(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => LogWalkinNoAnswer(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetRecentPlates(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetActiveEmergency(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => AcknowledgeEmergency(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => LogEmergencyVehicle(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => ConfirmSosGateOpened(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => ReportIncident(serviceLocator<GateRepository>()))
    ..registerLazySingleton(() => StartPatrol(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => ScanPatrolPoint(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetExpectedCouriers(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => RecordCourierExit(serviceLocator<GateRepository>()));
}
