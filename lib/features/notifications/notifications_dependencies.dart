import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import 'data/datasources/notifications_remote_data_source.dart';
import 'data/datasources/notifications_remote_data_source_impl.dart';
import 'data/repositories/notifications_repository_impl.dart';
import 'domain/repositories/notifications_repository.dart';
import 'domain/usecases/get_my_notifications.dart';
import 'domain/usecases/get_unread_notification_count.dart';
import 'domain/usecases/mark_notifications_read.dart';
import 'domain/usecases/mark_all_notifications_read.dart';

/// Everything the Notifications feature needs, created on first use.
void registerNotificationsFeature() {
  serviceLocator
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () => NotificationsRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(
          serviceLocator<NotificationsRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetMyNotifications(serviceLocator<NotificationsRepository>()))
    ..registerLazySingleton(() =>
        GetUnreadNotificationCount(serviceLocator<NotificationsRepository>()))
    ..registerLazySingleton(
        () => MarkNotificationsRead(serviceLocator<NotificationsRepository>()))
    ..registerLazySingleton(() =>
        MarkAllNotificationsRead(serviceLocator<NotificationsRepository>()));
}
