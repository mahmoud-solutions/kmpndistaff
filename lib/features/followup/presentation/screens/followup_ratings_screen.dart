import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/followup_rating_entity.dart';
import '../followup_routes.dart';
import '../widgets/followup_ratings/followup_ratings_body.dart';

class FollowupRatingsScreen extends StatelessWidget {
  const FollowupRatingsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.followupRatingsFilterLow.tr(),
        LocaleKeys.followupRatingsFilterHigh.tr(),
        LocaleKeys.followupRatingsFilterReviewed.tr(),
      ];

  List<FollowupRatingEntity> get _ratings => [
        FollowupRatingEntity(
          id: 'bathroom-leak',
          icon: AppIcons.droplets,
          title: LocaleKeys.followupSampleBathroomLeak.tr(),
          technicianName: LocaleKeys.followupSampleTamerName.tr(),
          score: 2,
        ),
        FollowupRatingEntity(
          id: 'entrance-bulb',
          icon: AppIcons.lightbulb,
          title: LocaleKeys.followupSampleBulb.tr(),
          technicianName: LocaleKeys.followupSampleHassanName.tr(),
          score: 5,
        ),
        FollowupRatingEntity(
          id: 'living-ac',
          icon: AppIcons.snowflake,
          title: LocaleKeys.followupSampleAcService.tr(),
          technicianName: LocaleKeys.followupSampleKarimName.tr(),
          score: 4,
        ),
        FollowupRatingEntity(
          id: 'kitchen-sink',
          icon: AppIcons.wrench,
          title: LocaleKeys.followupSampleSinkUnclog.tr(),
          technicianName: LocaleKeys.followupSampleAhmedName.tr(),
          score: 3,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: FollowupRatingsBody(
        filters: _filters,
        ratings: _ratings,
        onRatingPressed: (rating) =>
            context.push(FollowupRoutes.rating(rating.id)),
      ),
    );
  }
}
