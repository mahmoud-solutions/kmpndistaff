import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import 'data/datasources/desk_remote_data_source.dart';
import 'data/datasources/desk_remote_data_source_impl.dart';
import 'data/repositories/desk_repository_impl.dart';
import 'domain/repositories/desk_repository.dart';
import 'domain/usecases/receive_parcel.dart';
import 'domain/usecases/get_desk_home.dart';
import 'domain/usecases/get_parcels.dart';
import 'domain/usecases/log_parcel_call_attempt.dart';
import 'domain/usecases/get_stored_found_items.dart';
import 'domain/usecases/register_found_item.dart';
import 'domain/usecases/verify_identity_hint.dart';
import 'domain/usecases/hand_over_found_item.dart';
import 'domain/usecases/deliver_parcel.dart';
import 'domain/usecases/get_desk_unit_household.dart';

/// Everything the Desk feature needs, created on first use.
void registerDeskFeature() {
  serviceLocator
    ..registerLazySingleton<DeskRemoteDataSource>(
      () => DeskRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<DeskRepository>(
      () => DeskRepositoryImpl(serviceLocator<DeskRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => ReceiveParcel(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(() => GetDeskHome(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(() => GetParcels(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => LogParcelCallAttempt(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => GetStoredFoundItems(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => RegisterFoundItem(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => VerifyIdentityHint(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => HandOverFoundItem(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => DeliverParcel(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => GetDeskUnitHousehold(serviceLocator<DeskRepository>()));
}
