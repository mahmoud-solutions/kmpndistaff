import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_countdown_ring.dart';
import 'app_step_data.dart';
import 'app_step_row.dart';

class AppWaitingHero extends StatelessWidget {
  const AppWaitingHero({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.title,
    required this.line,
    required this.steps,
  });

  final int remainingSeconds;
  final int totalSeconds;
  final String title;
  final String line;
  final List<AppStepData> steps;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpace.s24),
      decoration: BoxDecoration(
          color: context.palette.inkCard, borderRadius: AppRadii.sheetAll),
      child: Column(
        children: [
          AppCountdownRing(
              remainingSeconds: remainingSeconds, totalSeconds: totalSeconds),
          Gap.h16,
          Text(title,
              textAlign: TextAlign.center,
              style: AppTextStyles.section.tint(AppColors.white)),
          Gap.h4,
          Text(line,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.tint(AppColors.grey400)),
          Gap.h16,
          AppStepRow(steps: steps),
        ],
      ),
    );
  }
}
