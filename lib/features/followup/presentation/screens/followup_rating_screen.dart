import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../widgets/followup_rating/followup_rating_body.dart';

class FollowupRatingScreen extends StatelessWidget {
  const FollowupRatingScreen({super.key, required this.ratingId});

  final String ratingId;

  @override
  Widget build(BuildContext context) {
    final technicianName = LocaleKeys.followupSampleTamerName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.followupRatingTitle.tr()),
      body: FollowupRatingBody(
        score: 2,
        scoreLabel: LocaleKeys.followupRatingTwoStars.tr(),
        comment: LocaleKeys.followupSampleComment.tr(),
        facts: [
          AppInfoLineData(
              icon: AppIcons.user,
              label: LocaleKeys.followupRatingTechnician.tr(),
              value: technicianName),
          AppInfoLineData(
            icon: AppIcons.droplets,
            label: LocaleKeys.followupRatingService.tr(),
            value: LocaleKeys.followupSampleBathroomLeak.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.followupRatingFinished.tr(),
            value: LocaleKeys.followupRatingTodayAt
                .tr(namedArgs: {'time': formatClock('09:10')}),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.followupRatingHint
            .tr(namedArgs: {'name': technicianName}),
        secondary: AppSecondaryButton(
          label: LocaleKeys.followupRatingCloseNoReopen.tr(),
          icon: AppIcons.check,
          onPressed: () => context.pop(),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.followupRatingReopen.tr(),
          icon: AppIcons.rotateCcw,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
