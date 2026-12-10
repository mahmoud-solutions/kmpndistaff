import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../followup_routes.dart';
import '../widgets/followup_home/followup_home_body.dart';

class FollowupHomeScreen extends StatelessWidget {
  const FollowupHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: FollowupHomeBody(
        staffName: LocaleKeys.rolesFollowupStaff.tr(),
        roleLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.followupHomeRoleTitle.tr(),
            'post': LocaleKeys.rolesFollowupPost.tr()
          },
        ),
        averageRating: '3.8',
        lowRatingCount: 1,
        reviewScoreLabel: LocaleKeys.followupRatingTwoStars.tr(),
        reviewTitle: LocaleKeys.followupSampleBathroomLeak.tr(),
        reviewLine: LocaleKeys.followupSampleLowLine.tr(),
        onLowRatingsPressed: () => context.go(FollowupRoutes.ratings),
        onReviewPressed: () =>
            context.push(FollowupRoutes.homeRating('bathroom-leak')),
        onByTechnicianPressed: () => context.push(FollowupRoutes.byTechnician),
      ),
    );
  }
}
