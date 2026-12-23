import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../helpers/helper_functions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_circle.dart';
import 'app_letter_avatar.dart';
import 'app_pressable.dart';

class AppListRowCard extends StatelessWidget {
  const AppListRowCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.letter,
    this.trailing,
    this.onTap,
    this.showsChevron = true,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final String? letter;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showsChevron;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onTap,
      semanticLabel: title,
      builder: (context, pressed) => AnimatedContainer(
        duration: AppConstants.pressAnimation,
        constraints: BoxConstraints(minHeight: AppSizes.rowCard),
        padding: EdgeInsets.all(AppSpace.s16),
        decoration: BoxDecoration(
            border: context.palette.cardBorder, //
            color: pressed ? palette.pressed : palette.card,
            borderRadius: AppRadii.cardAll),
        child: Row(
          children: [
            if (leading != null) ...[leading!, Gap.w12],
            if (leading == null && letter != null) ...[
              AppLetterAvatar(letter: letter!),
              Gap.w12
            ],
            if (leading == null && letter == null && icon != null) ...[
              AppIconCircle(icon: icon!),
              Gap.w12
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTextStyles.rowTitle.tint(palette.text)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: AppTextStyles.secondary
                            .tint(palette.textSecondary)),
                ],
              ),
            ),
            if (trailing != null) ...[Gap.w12, trailing!],
            if (trailing == null && showsChevron) ...[
              Gap.w12,
              Container(
                width: AppSizes.smallRoundButton,
                height: AppSizes.smallRoundButton,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    border: context.palette.circleBorder, //
                    color: palette.circle, shape: BoxShape.circle),
                child: Icon(listChevronIcon(context),
                    size: AppSizes.iconInCircle, color: palette.iconPlain),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
