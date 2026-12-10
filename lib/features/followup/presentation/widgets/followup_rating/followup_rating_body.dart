import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import 'followup_rating_comment_card_widget.dart';
import 'followup_rating_score_card_widget.dart';

class FollowupRatingBody extends StatelessWidget {
  const FollowupRatingBody({
    super.key,
    required this.score,
    required this.scoreLabel,
    required this.comment,
    required this.facts,
  });

  final int score;
  final String scoreLabel;
  final String comment;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FollowupRatingScoreCardWidget(score: score, label: scoreLabel),
          Gap.h12,
          FollowupRatingCommentCardWidget(comment: comment, facts: facts),
        ],
      ),
    );
  }
}
