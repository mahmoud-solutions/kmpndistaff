import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

class AppPhotoPlaceholder extends StatelessWidget {
  const AppPhotoPlaceholder(
      {super.key, required this.icon, required this.semanticLabel});

  final IconData icon;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: Container(
        height: AppSizes.photoArea,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: AppColors.charcoal, borderRadius: AppRadii.tileAll),
        child: Icon(icon, size: AppSizes.iconLarge, color: AppColors.grey400),
      ),
    );
  }
}
