import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../helpers/helper_functions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_card.dart';
import 'app_card_pill_button.dart';
import 'app_status_chip.dart';

class AppActionCard extends StatelessWidget {
  const AppActionCard({
    super.key,
    required this.chipIcon,
    required this.chipLabel,
    required this.title,
    required this.line,
    required this.buttonLabel,
    this.onPressed,
  });

  final IconData chipIcon;
  final String chipLabel;
  final String title;
  final String line;
  final String buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(icon: chipIcon, label: chipLabel),
          Gap.h8,
          Text(title, style: AppTextStyles.navTitle.tint(palette.text)),
          Gap.h4,
          Text(line,
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
          Gap.h16,
          AppCardPillButton(
            label: buttonLabel,
            icon: forwardArrowIcon(context),
            backgroundColor: palette.isDark ? AppColors.ash : AppColors.ink, //
            foregroundColor: palette.isDark ? AppColors.snow : AppColors.white, //
            borderColor: palette.isDark ? AppColors.edgeStrong : null, //
            isIconAfterLabel: true,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
