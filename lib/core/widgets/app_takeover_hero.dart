import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppTakeoverHero extends StatelessWidget {
  const AppTakeoverHero(
      {super.key, required this.icon, required this.title, required this.line});

  final IconData icon;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: AppSizes.takeoverCircle,
          height: AppSizes.takeoverCircle,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
              color: AppColors.lime, shape: BoxShape.circle),
          child: Icon(icon, size: AppSizes.takeoverIcon, color: AppColors.ink),
        ),
        Gap.h24,
        Text(title,
            textAlign: TextAlign.center,
            style: AppTextStyles.display.tint(AppColors.white)),
        Gap.h4,
        Text(line,
            textAlign: TextAlign.center,
            style: AppTextStyles.lead.tint(AppColors.grey400)),
      ],
    );
  }
}
