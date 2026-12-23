import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import '../../core/network/storage_files.dart'; //
import 'data/datasources/announcements_remote_data_source.dart';
import 'data/datasources/announcements_remote_data_source_impl.dart';
import 'data/repositories/announcements_repository_impl.dart';
import 'domain/repositories/announcements_repository.dart';
import 'domain/usecases/get_announcements_home.dart';
import 'domain/usecases/get_announcements.dart';
import 'domain/usecases/count_announcement_audience.dart';
import 'domain/usecases/publish_new_announcement.dart';
import 'domain/usecases/publish_announcement_now.dart';
import 'domain/usecases/get_announcement_zones.dart';
import 'domain/usecases/get_announcement_detail_use_case.dart'; //
import 'domain/usecases/get_announcement_targets_use_case.dart'; //
import 'domain/usecases/post_announcement_use_case.dart'; //
import 'domain/usecases/put_announcement_published_use_case.dart'; //

/// Everything the Announcements feature needs, created on first use.
void registerAnnouncementsFeature() {
  serviceLocator
    ..registerLazySingleton<AnnouncementsRemoteDataSource>(
      () => AnnouncementsRemoteDataSourceImpl( //
          serviceLocator<RpcClient>(), serviceLocator<StorageFiles>()), //
    )
    ..registerLazySingleton<AnnouncementsRepository>(
      () => AnnouncementsRepositoryImpl(
          serviceLocator<AnnouncementsRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetAnnouncementsHome(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(
        () => GetAnnouncements(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(() =>
        CountAnnouncementAudience(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(
        () => PublishNewAnnouncement(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(
        () => PublishAnnouncementNow(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(
        () => GetAnnouncementZones(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(() => GetAnnouncementTargetsUseCase( //
        serviceLocator<AnnouncementsRepository>())) //
    ..registerLazySingleton(() => GetAnnouncementDetailUseCase( //
        serviceLocator<AnnouncementsRepository>())) //
    ..registerLazySingleton(() => //
        PostAnnouncementUseCase(serviceLocator<AnnouncementsRepository>())) //
    ..registerLazySingleton(() => PutAnnouncementPublishedUseCase( //
        serviceLocator<AnnouncementsRepository>())); //
}
