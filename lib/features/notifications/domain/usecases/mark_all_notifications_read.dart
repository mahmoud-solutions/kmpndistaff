import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/notifications_repository.dart';

/// mark_all_notifications_read.
class MarkAllNotificationsRead extends UseCase<void, NoParams> {
  const MarkAllNotificationsRead(this._repository);

  final NotificationsRepository _repository;

  @override
  ResultVoid call(NoParams params) => _repository.markAllRead();
}
