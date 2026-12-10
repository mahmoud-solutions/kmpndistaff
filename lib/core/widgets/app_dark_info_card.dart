import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_card_pill_button.dart';
import 'app_dark_card.dart';

class AppDarkInfoCard extends StatelessWidget {
  const AppDarkInfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.line,
    this.buttonLabel,
    this.buttonIcon,
    this.onButtonPressed,
  });

  final IconData icon;
  final String title;
  final String line;
  final String? buttonLabel;
  final IconData? buttonIcon;
  final VoidCallback? onButtonPressed;

  @override
  Widget build(BuildContext context) {
    return AppDarkCard(
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: AppSizes.iconInCircle, color: AppColors.lime),
                Gap.w8,
                Expanded(
                    child: Text(title,
                        style:
                            AppTextStyles.rowTitle.tint(context.palette.text))),
              ],
            ),
            Gap.h4,
            Text(line,
                style: AppTextStyles.secondary
                    .tint(context.palette.textSecondary)),
            if (buttonLabel != null && buttonIcon != null) ...[
              Gap.h16,
              AppCardPillButton(
                label: buttonLabel!,
                icon: buttonIcon!,
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.ink,
                onPressed: onButtonPressed,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
