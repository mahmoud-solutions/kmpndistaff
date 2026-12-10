import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import 'data/datasources/followup_remote_data_source.dart';
import 'data/datasources/followup_remote_data_source_impl.dart';
import 'data/repositories/followup_repository_impl.dart';
import 'domain/repositories/followup_repository.dart';
import 'domain/usecases/get_followup_home.dart';
import 'domain/usecases/get_ratings.dart';
import 'domain/usecases/get_rating.dart';
import 'domain/usecases/get_ratings_by_technician.dart';
import 'domain/usecases/close_rating.dart';
import 'domain/usecases/reopen_from_rating.dart';

/// Everything the Followup feature needs, created on first use.
void registerFollowupFeature() {
  serviceLocator
    ..registerLazySingleton<FollowupRemoteDataSource>(
      () => FollowupRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<FollowupRepository>(
      () => FollowupRepositoryImpl(serviceLocator<FollowupRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetFollowupHome(serviceLocator<FollowupRepository>()))
    ..registerLazySingleton(
        () => GetRatings(serviceLocator<FollowupRepository>()))
    ..registerLazySingleton(
        () => GetRating(serviceLocator<FollowupRepository>()))
    ..registerLazySingleton(
        () => GetRatingsByTechnician(serviceLocator<FollowupRepository>()))
    ..registerLazySingleton(
        () => CloseRating(serviceLocator<FollowupRepository>()))
    ..registerLazySingleton(
        () => ReopenFromRating(serviceLocator<FollowupRepository>()));
}
