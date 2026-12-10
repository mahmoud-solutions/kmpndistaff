import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_card.dart';
import 'app_card_pill_button.dart';
import 'app_icon_circle.dart';
import 'app_notice_line.dart';
import 'app_notice_line_data.dart';

class AppNoticeCard extends StatelessWidget {
  const AppNoticeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.line,
    this.extraLines = const [],
    this.buttonLabel,
    this.buttonIcon,
    this.onButtonPressed,
  });

  final IconData icon;
  final String title;
  final String line;
  final List<AppNoticeLineData> extraLines;
  final String? buttonLabel;
  final IconData? buttonIcon;
  final VoidCallback? onButtonPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIconCircle(icon: icon),
              Gap.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: AppTextStyles.rowTitle.tint(palette.text)),
                    Text(line,
                        style: AppTextStyles.secondary
                            .tint(palette.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          for (var i = 0; i < extraLines.length; i++) ...[
            i == 0 ? Gap.h16 : Gap.h8,
            AppNoticeLine(data: extraLines[i]),
          ],
          if (buttonLabel != null && buttonIcon != null) ...[
            Gap.h16,
            AppCardPillButton(
              label: buttonLabel!,
              icon: buttonIcon!,
              backgroundColor: palette.isDark ? AppColors.white : AppColors.ink,
              foregroundColor: palette.isDark ? AppColors.ink : AppColors.white,
              onPressed: onButtonPressed,
            ),
          ],
        ],
      ),
    );
  }
}
