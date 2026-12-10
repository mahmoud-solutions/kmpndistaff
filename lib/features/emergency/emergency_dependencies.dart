import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import 'data/datasources/emergency_remote_data_source.dart';
import 'data/datasources/emergency_remote_data_source_impl.dart';
import 'data/repositories/emergency_repository_impl.dart';
import 'domain/repositories/emergency_repository.dart';
import 'domain/usecases/get_emergency_cases.dart';
import 'domain/usecases/get_compound_emergency.dart';
import 'domain/usecases/declare_emergency.dart';
import 'domain/usecases/end_emergency.dart';
import 'domain/usecases/set_sos_on_the_way.dart';
import 'domain/usecases/set_sos_arrived.dart';
import 'domain/usecases/request_sos_gate_open.dart';
import 'domain/usecases/end_sos_case.dart';

/// Everything the Emergency feature needs, created on first use.
void registerEmergencyFeature() {
  serviceLocator
    ..registerLazySingleton<EmergencyRemoteDataSource>(
      () => EmergencyRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<EmergencyRepository>(
      () =>
          EmergencyRepositoryImpl(serviceLocator<EmergencyRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetEmergencyCases(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => GetCompoundEmergency(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => DeclareEmergency(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => EndEmergency(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => SetSosOnTheWay(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => SetSosArrived(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => RequestSosGateOpen(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => EndSosCase(serviceLocator<EmergencyRepository>()));
}
