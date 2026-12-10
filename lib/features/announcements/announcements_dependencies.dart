import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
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

/// Everything the Announcements feature needs, created on first use.
void registerAnnouncementsFeature() {
  serviceLocator
    ..registerLazySingleton<AnnouncementsRemoteDataSource>(
      () => AnnouncementsRemoteDataSourceImpl(serviceLocator<RpcClient>()),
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
        () => GetAnnouncementZones(serviceLocator<AnnouncementsRepository>()));
}
