import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

class AppLoadingSpinner extends StatelessWidget {
  const AppLoadingSpinner({super.key, this.color = AppColors.lime});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppSizes.spinner,
      child: CircularProgressIndicator(
          strokeWidth: AppSizes.spinnerStroke, color: color),
    );
  }
}
