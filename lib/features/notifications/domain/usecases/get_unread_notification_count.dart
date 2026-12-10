import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/notifications_repository.dart';

/// unread_notification_count.
class GetUnreadNotificationCount extends UseCase<int, NoParams> {
  const GetUnreadNotificationCount(this._repository);

  final NotificationsRepository _repository;

  @override
  ResultFuture<int> call(NoParams params) => _repository.getUnreadCount();
}
