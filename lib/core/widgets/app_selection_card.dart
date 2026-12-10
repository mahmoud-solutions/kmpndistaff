import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';
import 'app_pressable.dart';

class AppSelectionCard extends StatelessWidget {
  const AppSelectionCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.isSelected,
    this.onTap,
    this.isOnCard = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool isOnCard;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final background = isSelected
        ? (palette.isDark ? AppColors.graphite : AppColors.ink)
        : (isOnCard ? palette.chipOnCard : palette.card);
    return AppPressable(
      onTap: onTap,
      semanticLabel: title,
      builder: (context, pressed) => AnimatedOpacity(
        duration: AppConstants.pressAnimation,
        opacity: pressed ? AppConstants.pressedOpacity : 1,
        child: Container(
          constraints: BoxConstraints(minHeight: AppSizes.rowCard),
          padding: EdgeInsets.all(AppSpace.s16),
          decoration:
              BoxDecoration(color: background, borderRadius: AppRadii.cardAll),
          child: Row(
            children: [
              Container(
                width: AppSizes.avatar,
                height: AppSizes.avatar,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? (palette.isDark
                          ? AppColors.charcoal
                          : AppColors.graphite)
                      : palette.circleOnPage,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon,
                    size: AppSizes.iconInCircle,
                    color: isSelected ? AppColors.lime : palette.iconPlain),
              ),
              Gap.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title,
                        style: AppTextStyles.rowTitle
                            .tint(isSelected ? AppColors.white : palette.text)),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: AppTextStyles.secondary.tint(isSelected
                            ? AppColors.grey400
                            : palette.textSecondary),
                      ),
                  ],
                ),
              ),
              Gap.w12,
              Container(
                width: AppSizes.icon,
                height: AppSizes.icon,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.lime : null,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? null
                      : Border.all(color: palette.outline, width: 2),
                ),
                child: isSelected
                    ? Icon(AppIcons.check,
                        size: AppSizes.iconSmall, color: AppColors.ink)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
