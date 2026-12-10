import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';

class AppResultHero extends StatelessWidget {
  const AppResultHero(
      {super.key,
      required this.isAllowed,
      required this.title,
      required this.line,
      this.icon});

  final bool isAllowed;
  final String title;
  final String line;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpace.s24),
      decoration: BoxDecoration(
        color: isAllowed ? AppColors.lime : palette.inkCard,
        borderRadius: AppRadii.sheetAll,
      ),
      child: Column(
        children: [
          Container(
            width: AppSizes.resultHeroCircle,
            height: AppSizes.resultHeroCircle,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: isAllowed ? AppColors.ink : AppColors.graphite,
                shape: BoxShape.circle),
            child: Icon(
              icon ?? (isAllowed ? AppIcons.check : AppIcons.x),
              size: AppSizes.resultHeroIcon,
              color: AppColors.lime,
            ),
          ),
          Gap.h16,
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.display
                .tint(isAllowed ? AppColors.ink : AppColors.white),
          ),
          Gap.h4,
          Text(
            line,
            textAlign: TextAlign.center,
            style: AppTextStyles.body
                .tint(isAllowed ? AppColors.ink : AppColors.grey400),
          ),
        ],
      ),
    );
  }
}
