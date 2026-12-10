import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';

class FollowupRatingCommentCardWidget extends StatelessWidget {
  const FollowupRatingCommentCardWidget(
      {super.key, required this.comment, required this.facts});

  final String comment;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(LocaleKeys.followupRatingComment.tr(),
              style: AppTextStyles.label.tint(palette.textSecondary)),
          Gap.h8,
          Text(comment, style: AppTextStyles.body.tint(palette.text)),
          Gap.h16,
          AppInfoList(lines: facts),
        ],
      ),
    );
  }
}
