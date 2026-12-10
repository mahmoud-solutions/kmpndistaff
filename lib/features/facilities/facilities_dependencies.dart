import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import 'data/datasources/facilities_remote_data_source.dart';
import 'data/datasources/facilities_remote_data_source_impl.dart';
import 'data/repositories/facilities_repository_impl.dart';
import 'domain/repositories/facilities_repository.dart';
import 'domain/usecases/get_facilities_status.dart';
import 'domain/usecases/get_facility_bookings.dart';
import 'domain/usecases/search_facility_bookings.dart';
import 'domain/usecases/check_in_facility_booking.dart';
import 'domain/usecases/count_facility_in.dart';
import 'domain/usecases/count_facility_out.dart';
import 'domain/usecases/preview_facility_closure.dart';
import 'domain/usecases/close_facility.dart';

/// Everything the Facilities feature needs, created on first use.
void registerFacilitiesFeature() {
  serviceLocator
    ..registerLazySingleton<FacilitiesRemoteDataSource>(
      () => FacilitiesRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<FacilitiesRepository>(
      () => FacilitiesRepositoryImpl(
          serviceLocator<FacilitiesRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetFacilitiesStatus(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => GetFacilityBookings(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => SearchFacilityBookings(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => CheckInFacilityBooking(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => CountFacilityIn(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => CountFacilityOut(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => PreviewFacilityClosure(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => CloseFacility(serviceLocator<FacilitiesRepository>()));
}
