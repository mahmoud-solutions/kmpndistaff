import 'package:equatable/equatable.dart';

import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_search.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';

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

/// A row of `my_notifications`.
class StaffNotificationEntity extends Equatable {
  const StaffNotificationEntity({
    required this.id,
    required this.type,
    required this.createdAt,
    this.category,
    this.title,
    this.body,
    this.readAt,
  });

  final String id;

  /// For example gate.walkin.approved or parcel_received.
  final String type;
  final String? category;
  final DateTime createdAt;

  /// Taken from the notification's params when the server sends them.
  final String? title;
  final String? body;
  final DateTime? readAt;

  bool get isUnread => readAt == null;

  @override
  List<Object?> get props => [id, readAt];
}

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

/// unread_notification_count.
class GetUnreadNotificationCount extends UseCase<int, NoParams> {
  const GetUnreadNotificationCount(this._repository);

  final NotificationsRepository _repository;

  @override
  ResultFuture<int> call(NoParams params) => _repository.getUnreadCount();
}

/// mark_all_notifications_read.
class MarkAllNotificationsRead extends UseCase<void, NoParams> {
  const MarkAllNotificationsRead(this._repository);

  final NotificationsRepository _repository;

  @override
  ResultVoid call(NoParams params) => _repository.markAllRead();
}

/// mark_notifications_read for specific ids.
class MarkNotificationsRead extends UseCase<void, List<String>> {
  const MarkNotificationsRead(this._repository);

  final NotificationsRepository _repository;

  @override
  ResultVoid call(List<String> params) => _repository.markRead(params);
}

/// Calls of the Notifications feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class NotificationsRemoteDataSource {
  Future<List<StaffNotificationEntity>> getMyNotifications(
      {String? category, String? before, int? limit});

  Future<int> getUnreadCount();

  Future<void> markRead(List<String> ids);

  Future<void> markAllRead();
}

/// Section W1-07 of the API guide (the in-app inbox).
class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  NotificationsRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  @override
  Future<List<StaffNotificationEntity>> getMyNotifications({
    String? category,
    String? before,
    int? limit,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('my_notifications', {
      'p_category': category,
      'p_before': before,
      'p_limit': limit,
    });
    return [
      for (final row in rows)
        () {
          final params =
              row.readMapOrNull('params') ?? const <String, dynamic>{};
          return StaffNotificationEntity(
            id: row.readStringOrDefault('id'),
            type: row.readStringOrDefault('type'),
            category: row.readStringOrNull('category'),
            createdAt:
                row.readLocalDateTimeOrNull('created_at') ?? DateTime.now(),
            readAt: row.readLocalDateTimeOrNull('read_at'),
            title: params.findFirstString(
              const ['title', 'title_ar', 'headline', 'subject'],
              maxDepth: 0,
            ),
            body: params.findFirstString(
              const ['body', 'message', 'line', 'unit_name', 'visitor_name'],
              maxDepth: 0,
            ),
          );
        }(),
    ];
  }

  @override
  Future<int> getUnreadCount() async {
    final result = await _rpc.callRpcFunction('unread_notification_count');
    return result is num ? result.toInt() : 0;
  }

  @override
  Future<void> markRead(List<String> ids) => _rpc.callRpcFunction(
        'mark_notifications_read',
        {'p_ids': ids},
      );

  @override
  Future<void> markAllRead() =>
      _rpc.callRpcFunction('mark_all_notifications_read');
}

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
