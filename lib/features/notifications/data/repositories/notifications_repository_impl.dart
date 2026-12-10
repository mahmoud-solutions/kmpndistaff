import '../../../../core/result/result.dart';
import '../../domain/entities/staff_notification_entity.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_data_source.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl(this._remote);

  final NotificationsRemoteDataSource _remote;

  @override
  ResultFuture<List<StaffNotificationEntity>> getMyNotifications(
          {String? category, String? before, int? limit}) =>
      runAndCatchFailure(() => _remote.getMyNotifications(
          category: category, before: before, limit: limit));

  @override
  ResultFuture<int> getUnreadCount() =>
      runAndCatchFailure(() => _remote.getUnreadCount());

  @override
  ResultVoid markRead(List<String> ids) =>
      runAndCatchFailure(() => _remote.markRead(ids));

  @override
  ResultVoid markAllRead() => runAndCatchFailure(() => _remote.markAllRead());
}
