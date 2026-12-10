import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_notification_card.dart';
import '../../../../../core/widgets/app_notification_data.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../domain/entities/gate_notification_entity.dart';
import '../../../domain/entities/gate_notification_section_entity.dart';

class GateNotificationsSectionWidget extends StatelessWidget {
  const GateNotificationsSectionWidget({
    super.key,
    required this.section,
    this.onLinkPressed,
    this.onNotificationPressed,
  });

  final GateNotificationSectionEntity section;
  final VoidCallback? onLinkPressed;
  final ValueChanged<GateNotificationEntity>? onNotificationPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: section.title,
          linkLabel: section.linkLabel,
          onLinkPressed:
              section.linkLabel == null ? null : (onLinkPressed ?? () {}),
        ),
        for (var i = 0; i < section.items.length; i++) ...[
          if (i > 0) Gap.h8,
          AppNotificationCard(
            newLabel: LocaleKeys.notificationsNewBadge.tr(),
            onTap: onNotificationPressed == null
                ? null
                : () => onNotificationPressed!(section.items[i]),
            data: AppNotificationData(
              icon: section.items[i].icon,
              title: section.items[i].title,
              line: section.items[i].line,
              time: section.items[i].time,
              isUnread: section.items[i].isUnread,
            ),
          ),
        ],
      ],
    );
  }
}
