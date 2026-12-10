import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_dark_card.dart';
import 'app_icon_circle.dart';
import 'app_small_pill_button.dart';

class AppDarkNoticeRow extends StatelessWidget {
  const AppDarkNoticeRow({
    super.key,
    required this.icon,
    required this.title,
    required this.line,
    this.actionLabel,
    this.onActionPressed,
    this.actionIcon,
    this.isActionFilled = false,
  });

  final IconData icon;
  final String title;
  final String line;
  final String? actionLabel;
  final VoidCallback? onActionPressed;
  final IconData? actionIcon;
  final bool isActionFilled;

  @override
  Widget build(BuildContext context) {
    return AppDarkCard(
      child: Builder(
        builder: (context) => Row(
          children: [
            AppIconCircle(icon: icon),
            Gap.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTextStyles.rowTitle.tint(context.palette.text)),
                  Text(line,
                      style: AppTextStyles.secondary
                          .tint(context.palette.textSecondary)),
                ],
              ),
            ),
            if (actionLabel != null) ...[
              Gap.w12,
              AppSmallPillButton(
                label: actionLabel!,
                icon: actionIcon,
                isFilled: isActionFilled,
                onPressed: onActionPressed ?? () {},
              ),
            ],
          ],
        ),
      ),
    );
  }
}
