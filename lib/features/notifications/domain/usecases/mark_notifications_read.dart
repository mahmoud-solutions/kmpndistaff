import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/notifications_repository.dart';

/// mark_notifications_read for specific ids.
class MarkNotificationsRead extends UseCase<void, List<String>> {
  const MarkNotificationsRead(this._repository);

  final NotificationsRepository _repository;

  @override
  ResultVoid call(List<String> params) => _repository.markRead(params);
}
