import '../../../../core/network/rpc_client.dart';
import '../../../../core/utils/json_search.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/staff_notification_entity.dart';
import 'notifications_remote_data_source.dart';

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
