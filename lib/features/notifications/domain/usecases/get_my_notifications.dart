import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/staff_notification_entity.dart';
import '../repositories/notifications_repository.dart';

class GetMyNotificationsParams extends Equatable {
  const GetMyNotificationsParams({
    this.category,
    this.before,
    this.limit,
  });

  final String? category;
  final String? before;
  final int? limit;

  @override
  List<Object?> get props => [category, before, limit];
}

/// my_notifications, newest first, with optional category and cursor pagination.
class GetMyNotifications
    extends UseCase<List<StaffNotificationEntity>, GetMyNotificationsParams> {
  const GetMyNotifications(this._repository);

  final NotificationsRepository _repository;

  @override
  ResultFuture<List<StaffNotificationEntity>> call(
          GetMyNotificationsParams params) =>
      _repository.getMyNotifications(
          category: params.category,
          before: params.before,
          limit: params.limit);
}
