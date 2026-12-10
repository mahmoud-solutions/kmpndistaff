import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_notification_entity.dart';
import '../../domain/entities/gate_notification_section_entity.dart';
import '../widgets/gate_notifications/gate_notifications_body.dart';

class GateNotificationsScreen extends StatelessWidget {
  const GateNotificationsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.notificationsUnread
            .tr(namedArgs: {'count': ltrIsolate('3')}),
      ];

  List<GateNotificationSectionEntity> get _sections => [
        GateNotificationSectionEntity(
          title: LocaleKeys.commonToday.tr(),
          linkLabel: LocaleKeys.notificationsMarkAllRead.tr(),
          items: [
            GateNotificationEntity(
              icon: AppIcons.userCheck,
              title: LocaleKeys.gateSampleN1Title.tr(),
              line: LocaleKeys.gateSampleN1Line.tr(),
              time: LocaleKeys.gateSampleMinutes5.tr(),
              isUnread: true,
            ),
            GateNotificationEntity(
              icon: AppIcons.car,
              title: LocaleKeys.gateSampleN2Title.tr(),
              line: LocaleKeys.gateSampleN2Line.tr(),
              time: LocaleKeys.gateSampleMinutes12.tr(),
              isUnread: true,
            ),
            GateNotificationEntity(
              icon: AppIcons.truck,
              title: LocaleKeys.gateSampleN3Title.tr(),
              line: LocaleKeys.gateSampleN3Line.tr(),
              time: formatClock('08:10'),
              isUnread: true,
            ),
            GateNotificationEntity(
              icon: AppIcons.package,
              title: LocaleKeys.gateSampleN4Title.tr(),
              line: LocaleKeys.gateSampleN4Line.tr(),
              time: formatClock('07:45'),
            ),
          ],
        ),
        GateNotificationSectionEntity(
          title: LocaleKeys.notificationsYesterday.tr(),
          items: [
            GateNotificationEntity(
              icon: AppIcons.shieldCheck,
              title: LocaleKeys.gateSampleN5Title.tr(),
              line: LocaleKeys.gateSampleN5Line.tr(),
              time: formatClock('22:40'),
            ),
            GateNotificationEntity(
              icon: AppIcons.ban,
              title: LocaleKeys.gateSampleN6Title.tr(),
              line: LocaleKeys.gateSampleN6Line.tr(),
              time: formatClock('18:05'),
            ),
          ],
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      backRow: AppBackRow(title: LocaleKeys.commonNotifications.tr()),
      body: GateNotificationsBody(filters: _filters, sections: _sections),
    );
  }
}
