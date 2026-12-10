import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_label.dart';
import 'app_pressable.dart';
import 'app_tab_item_data.dart';

class AppFloatingTabBarItem extends StatelessWidget {
  const AppFloatingTabBarItem(
      {super.key,
      required this.data,
      required this.isActive,
      required this.onTap});

  final AppTabItemData data;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      semanticLabel: data.label,
      builder: (context, pressed) => AnimatedContainer(
        duration: AppConstants.stateAnimation,
        height: AppSizes.tabItem,
        constraints: BoxConstraints(minWidth: AppSizes.tabItem),
        padding: EdgeInsets.symmetric(horizontal: isActive ? AppSpace.s16 : 0),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? AppColors.lime : AppColors.graphite,
          borderRadius: AppRadii.pillAll,
        ),
        child: isActive
            ? AppIconLabel(
                label: data.label,
                icon: data.icon,
                style: AppTextStyles.labelStrong,
                color: AppColors.ink)
            : Icon(data.icon, size: AppSizes.icon, color: AppColors.grey400),
      ),
    );
  }
}
