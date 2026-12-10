import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppNotificationTimeColumn extends StatelessWidget {
  const AppNotificationTimeColumn(
      {super.key, required this.time, this.newLabel});

  final String time;
  final String? newLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: AppSizes.notificationTimeColumn,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(time,
              maxLines: 1,
              softWrap: false,
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
          if (newLabel != null) ...[
            Gap.h8,
            Container(
              height: AppSizes.newBadge,
              padding: EdgeInsets.symmetric(horizontal: AppSpace.s8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: palette.circle, borderRadius: AppRadii.pillAll),
              child: Text(newLabel!,
                  style: AppTextStyles.label.tint(palette.text)),
            ),
          ],
        ],
      ),
    );
  }
}
