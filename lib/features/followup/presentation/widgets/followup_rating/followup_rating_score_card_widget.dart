import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_star_rating.dart';

class FollowupRatingScoreCardWidget extends StatelessWidget {
  const FollowupRatingScoreCardWidget(
      {super.key, required this.score, required this.label});

  final int score;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          AppStarRating(filledCount: score),
          Gap.h12,
          Text(label,
              textAlign: TextAlign.center,
              style: AppTextStyles.bigNumber.tint(context.palette.text)),
        ],
      ),
    );
  }
}
