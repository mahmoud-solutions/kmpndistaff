import 'package:flutter/widgets.dart';

import '../helpers/helper_functions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_countdown_ring_painter.dart';

class AppCountdownRing extends StatelessWidget {
  const AppCountdownRing(
      {super.key, required this.remainingSeconds, required this.totalSeconds});

  final int remainingSeconds;
  final int totalSeconds;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppSizes.countdownRing,
      child: CustomPaint(
        painter: AppCountdownRingPainter(
          progress: totalSeconds <= 0 ? 0 : remainingSeconds / totalSeconds,
          trackColor: AppColors.graphite,
          arcColor: AppColors.lime,
          strokeWidth: AppSizes.countdownStroke,
        ),
        child: Center(
          child: Text(formatCountdown(remainingSeconds),
              style: AppTextStyles.countdown.tint(AppColors.white)),
        ),
      ),
    );
  }
}
