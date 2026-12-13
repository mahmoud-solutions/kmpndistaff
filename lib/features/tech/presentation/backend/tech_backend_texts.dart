import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/tech_task_entity.dart';
import '../../domain/entities/tech_work_order_entity.dart';

/// Texts and icons for the technician's work orders.
abstract final class TechBackendTexts {
  /// The fault screen's three chips, in order.
  static const List<String> faultTrades = ['plumbing', 'electricity', 'other'];

  static String trade(String? code) => switch (code) {
        'plumbing' => LocaleKeys.techBackendTradePlumbing.tr(),
        'electricity' => LocaleKeys.techBackendTradeElectricity.tr(),
        'ac' => LocaleKeys.techBackendTradeAc.tr(),
        'carpentry' => LocaleKeys.techBackendTradeCarpentry.tr(),
        'cleaning' => LocaleKeys.techBackendTradeCleaning.tr(),
        'delivery' => LocaleKeys.techBackendTradeDelivery.tr(),
        _ => LocaleKeys.techBackendTradeOther.tr(),
      };

  static String status(WorkOrderStatus status) => switch (status) {
        WorkOrderStatus.newOrder ||
        WorkOrderStatus.reopened =>
          LocaleKeys.techBackendStatusNew.tr(),
        WorkOrderStatus.onTheWay => LocaleKeys.techBackendStatusOnTheWay.tr(),
        WorkOrderStatus.inProgress =>
          LocaleKeys.techBackendStatusInProgress.tr(),
        WorkOrderStatus.waitingForPart =>
          LocaleKeys.techBackendStatusWaitingPart.tr(),
        WorkOrderStatus.done => LocaleKeys.techBackendStatusDone.tr(),
        WorkOrderStatus.notSolved ||
        WorkOrderStatus.cancelled =>
          LocaleKeys.techBackendStatusNotSolved.tr(),
      };

  static IconData icon(TechWorkOrderEntity order) => switch (order.status) {
        WorkOrderStatus.done => AppIcons.circleCheck,
        WorkOrderStatus.waitingForPart => AppIcons.circlePause,
        WorkOrderStatus.notSolved ||
        WorkOrderStatus.cancelled =>
          AppIcons.circleX,
        _ => order.trade == 'cleaning' ? AppIcons.sparkles : AppIcons.wrench,
      };

  static String title(TechWorkOrderEntity order) =>
      order.title ?? trade(order.trade);

  /// «فيلا 27، جارية الآن» (+ عاجلة).
  static String line(TechWorkOrderEntity order) => [
        order.unitName ?? order.place,
        status(order.status),
        if (order.isUrgent) LocaleKeys.techBackendUrgent.tr(),
      ].whereType<String>().join('، ');

  static String photosLabel(int count) => switch (count) {
        1 => LocaleKeys.techBackendPhotoOne.tr(),
        2 => LocaleKeys.techBackendPhotoTwo.tr(),
        _ => LocaleKeys.techBackendPhotoMany
            .tr(namedArgs: {'count': ltrIsolate('$count')}),
      };

  static String windowLabel(String code) => switch (code) {
        'morning' => LocaleKeys.techBackendWindowMorning.tr(),
        'afternoon' => LocaleKeys.techBackendWindowAfternoon.tr(),
        'evening' => LocaleKeys.techBackendWindowEvening.tr(),
        _ => code,
      };

  static String time(TechWorkOrderEntity order) {
    final dueAt = order.dueAt;
    if (order.preferredWindow case final window?) return windowLabel(window);
    return dueAt == null ? '' : clockOf(dueAt);
  }

  static TechTaskEntity row(TechWorkOrderEntity order) => TechTaskEntity(
        id: order.id,
        icon: icon(order),
        title: title(order),
        line: line(order),
        time: time(order),
      );
}
