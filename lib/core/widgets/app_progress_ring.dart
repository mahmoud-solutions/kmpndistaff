import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_countdown_ring_painter.dart';

class AppProgressRing extends StatelessWidget {
  const AppProgressRing(
      {super.key, required this.progress, required this.label});

  final double progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppSizes.countdownRing,
      child: CustomPaint(
        painter: AppCountdownRingPainter(
          progress: progress.clamp(0, 1),
          trackColor: AppColors.graphite,
          arcColor: AppColors.lime,
          strokeWidth: AppSizes.countdownStroke,
        ),
        child: Center(
            child: Text(label,
                style: AppTextStyles.countdown.tint(AppColors.white))),
      ),
    );
  }
}
