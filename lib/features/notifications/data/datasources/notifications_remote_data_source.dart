import '../../domain/entities/staff_notification_entity.dart';

/// Calls of the Notifications feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class NotificationsRemoteDataSource {
  Future<List<StaffNotificationEntity>> getMyNotifications(
      {String? category, String? before, int? limit});

  Future<int> getUnreadCount();

  Future<void> markRead(List<String> ids);

  Future<void> markAllRead();
}
