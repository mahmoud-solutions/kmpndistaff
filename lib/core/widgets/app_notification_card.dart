import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_card.dart';
import 'app_icon_circle.dart';
import 'app_notification_data.dart';
import 'app_notification_time_column.dart';
import 'app_pressable.dart';

class AppNotificationCard extends StatelessWidget {
  const AppNotificationCard({
    super.key,
    required this.data,
    required this.newLabel,
    this.onTap,
  });

  final AppNotificationData data;
  final String newLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final card = AppCard(
      padding: EdgeInsets.all(AppSpace.s16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconCircle(icon: data.icon),
          Gap.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  maxLines: 2,
                  style: (data.isUnread
                          ? AppTextStyles.rowTitle
                              .copyWith(fontWeight: FontWeight.w700)
                          : AppTextStyles.rowTitle)
                      .tint(palette.text),
                ),
                Text(data.line,
                    style: AppTextStyles.secondary.tint(palette.textSecondary)),
              ],
            ),
          ),
          Gap.w12,
          AppNotificationTimeColumn(
              time: data.time, newLabel: data.isUnread ? newLabel : null),
        ],
      ),
    );
    if (onTap == null) return card;
    return AppPressable(
      onTap: onTap,
      semanticLabel: data.title,
      builder: (_, __) => card,
    );
  }
}
