import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppRouteMapMarker extends StatelessWidget {
  const AppRouteMapMarker(
      {super.key, required this.letter, required this.label});

  final String letter;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSizes.routePoint,
          height: AppSizes.routePoint,
          alignment: Alignment.center,
          decoration:
              const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
          child: Text(letter,
              style: AppTextStyles.labelStrong.tint(AppColors.lime)),
        ),
        Gap.h4,
        Container(
          padding: EdgeInsets.symmetric(horizontal: AppSpace.s8),
          decoration: BoxDecoration(
              color: AppColors.ink, borderRadius: AppRadii.pillAll),
          child: Text(label,
              maxLines: 1,
              softWrap: false,
              style: AppTextStyles.label.tint(AppColors.white)),
        ),
      ],
    );
  }
}
