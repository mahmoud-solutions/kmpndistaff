import '../../../../core/result/result.dart';
import '../entities/staff_notification_entity.dart';

abstract interface class NotificationsRepository {
  /// my_notifications, newest first, with optional category and cursor pagination.
  ResultFuture<List<StaffNotificationEntity>> getMyNotifications(
      {String? category, String? before, int? limit});

  /// unread_notification_count.
  ResultFuture<int> getUnreadCount();

  /// mark_notifications_read for specific ids.
  ResultVoid markRead(List<String> ids);

  /// mark_all_notifications_read.
  ResultVoid markAllRead();
}
