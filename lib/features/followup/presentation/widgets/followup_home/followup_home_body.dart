import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_action_card.dart';
import '../../../../../core/widgets/app_home_header.dart';
import '../../../../../core/widgets/app_lime_tile.dart';
import '../../../../../core/widgets/app_lime_tile_pair.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_top_sheet.dart';

class FollowupHomeBody extends StatelessWidget {
  const FollowupHomeBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.averageRating,
    required this.lowRatingCount,
    required this.reviewScoreLabel,
    required this.reviewTitle,
    required this.reviewLine,
    this.onLowRatingsPressed,
    this.onReviewPressed,
    this.onByTechnicianPressed,
  });

  final String staffName;
  final String roleLine;
  final String averageRating;
  final int lowRatingCount;
  final String reviewScoreLabel;
  final String reviewTitle;
  final String reviewLine;
  final VoidCallback? onLowRatingsPressed;
  final VoidCallback? onReviewPressed;
  final VoidCallback? onByTechnicianPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTopSheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppHomeHeader(
                letter: firstLetter(staffName),
                greeting: LocaleKeys.commonGoodMorning
                    .tr(namedArgs: {'name': staffName.split(' ').first}),
                line: roleLine,
                onNotificationsPressed: () {},
              ),
              Gap.h24,
              AppLimeTilePair(
                startTile: AppLimeTile(
                    number: averageRating,
                    label: LocaleKeys.followupHomeAverage.tr()),
                endTile: AppLimeTile(
                  number: '$lowRatingCount',
                  label: LocaleKeys.followupHomeLow.tr(),
                  onTap: onLowRatingsPressed,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(title: LocaleKeys.followupHomeNeedsReview.tr()),
              AppActionCard(
                chipIcon: AppIcons.star,
                chipLabel: reviewScoreLabel,
                title: reviewTitle,
                line: reviewLine,
                buttonLabel: LocaleKeys.followupHomeReview.tr(),
                onPressed: onReviewPressed,
              ),
              Gap.h12,
              AppSecondaryButton(
                label: LocaleKeys.followupHomeByTechnician.tr(),
                icon: AppIcons.users,
                onPressed: onByTechnicianPressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
