import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../notifications/domain/entities/staff_notification_entity.dart';
import '../../../notifications/domain/usecases/get_my_notifications.dart';
import '../../../notifications/domain/usecases/mark_all_notifications_read.dart';
import '../../../notifications/domain/usecases/mark_notifications_read.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/gate_notification_entity.dart';
import '../../domain/entities/gate_notification_section_entity.dart';
import '../backend/gate_backend_texts.dart';
import '../widgets/gate_notifications/gate_notifications_body.dart';

class StaffGateNotificationsScreen extends StatefulWidget {
  const StaffGateNotificationsScreen({super.key});

  @override
  State<StaffGateNotificationsScreen> createState() =>
      _StaffGateNotificationsScreenState();
}

class _StaffGateNotificationsScreenState
    extends State<StaffGateNotificationsScreen> {
  static const int _pageSize = 50;
  final List<StaffNotificationEntity> _extraPages = [];
  bool _hasMore = true;
  bool _isLoadingMore = false;

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static GateNotificationEntity _itemOf(StaffNotificationEntity notification) {
    final isToday = _isSameDay(notification.createdAt, DateTime.now());
    return GateNotificationEntity(
      id: notification.id,
      icon: notification.type.contains('walkin') ||
              notification.type.contains('gate')
          ? AppIcons.userCheck
          : notification.type.contains('parcel')
              ? AppIcons.package
              : notification.type.contains('emergency') ||
                      notification.type.contains('sos')
                  ? AppIcons.siren
                  : AppIcons.bell,
      title: notification.title ??
          notification.type.replaceAll(RegExp(r'[._]'), ' '),
      line: notification.body ?? '',
      time: isToday
          ? GateBackendTexts.timeAgo(notification.createdAt)
          : formatClock(clockOf(notification.createdAt)),
      isUnread: notification.isUnread,
    );
  }

  Future<void> _loadMore(String lastId) async {
    if (_isLoadingMore) return;
    setState(() => _isLoadingMore = true);
    final result = await serviceLocator<GetMyNotifications>()(
      GetMyNotificationsParams(before: lastId, limit: _pageSize),
    );
    if (!mounted) return;
    setState(() => _isLoadingMore = false);
    result.match(
      context.showFailureMessage,
      (page) => setState(() {
        _extraPages.addAll(page);
        if (page.length < _pageSize) _hasMore = false;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.commonNotifications.tr());
    return AppLoadView<List<StaffNotificationEntity>>(
      load: () => serviceLocator<GetMyNotifications>()(
        const GetMyNotificationsParams(limit: _pageSize),
      ),
      backRow: backRow,
      hasTabBar: true,
      builder: (context, firstPage, reload) {
        final notifications = [...firstPage, ..._extraPages];
        final canLoadMore = _hasMore &&
            (firstPage.length >= _pageSize || _extraPages.isNotEmpty) &&
            notifications.isNotEmpty;
        final now = DateTime.now();
        final today = [
          for (final notification in notifications)
            if (_isSameDay(notification.createdAt, now)) _itemOf(notification),
        ];
        final earlier = [
          for (final notification in notifications)
            if (!_isSameDay(notification.createdAt, now)) _itemOf(notification),
        ];
        final unread =
            notifications.where((notification) => notification.isUnread).length;
        return AppScaffold(
          backRow: backRow,
          hasTabBar: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GateNotificationsBody(
                filters: [
                  LocaleKeys.commonAll.tr(),
                  LocaleKeys.notificationsUnread
                      .tr(namedArgs: {'count': ltrIsolate('$unread')}),
                ],
                sections: [
                  if (today.isNotEmpty)
                    GateNotificationSectionEntity(
                      title: LocaleKeys.commonToday.tr(),
                      linkLabel: LocaleKeys.notificationsMarkAllRead.tr(),
                      items: today,
                    ),
                  if (earlier.isNotEmpty)
                    GateNotificationSectionEntity(
                      title: LocaleKeys.notificationsBackendEarlier.tr(),
                      linkLabel: today.isEmpty
                          ? LocaleKeys.notificationsMarkAllRead.tr()
                          : null,
                      items: earlier,
                    ),
                ],
                onMarkAllReadPressed: () async {
                  final result =
                      await serviceLocator<MarkAllNotificationsRead>()(
                          const NoParams());
                  if (!context.mounted) return;
                  result.match(context.showFailureMessage, (_) {
                    _extraPages.clear();
                    _hasMore = true;
                    reload();
                  });
                },
                onNotificationPressed: (item) async {
                  final id = item.id;
                  if (!item.isUnread || id == null || id.isEmpty) return;
                  final result =
                      await serviceLocator<MarkNotificationsRead>()([id]);
                  if (!context.mounted) return;
                  result.match(context.showFailureMessage, (_) {
                    _extraPages.clear();
                    _hasMore = true;
                    reload();
                  });
                },
              ),
              if (canLoadMore) ...[
                Gap.h16,
                Padding(
                  padding: AppSpace.screenHorizontal,
                  child: AppSecondaryButton(
                    label: LocaleKeys.notificationsBackendLoadMore.tr(),
                    icon: AppIcons.history,
                    onPressed: _isLoadingMore
                        ? null
                        : () => _loadMore(notifications.last.id),
                  ),
                ),
              ],
              if (notifications.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.bell,
                  title: LocaleKeys.notificationsBackendEmpty.tr(),
                  line: LocaleKeys.notificationsBackendEmptyLine.tr(),
                ),
            ],
          ),
        );
      },
    );
  }
}
