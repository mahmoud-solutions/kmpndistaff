import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../../tech/presentation/backend/tech_backend_texts.dart';
import '../../domain/entities/followup_backend_entities.dart';
import '../../domain/entities/followup_rating_entity.dart';
import '../../domain/entities/followup_technician_score_entity.dart';
import '../../domain/usecases/close_rating.dart';
import '../../domain/usecases/get_followup_home.dart';
import '../../domain/usecases/get_rating.dart';
import '../../domain/usecases/get_ratings.dart';
import '../../domain/usecases/get_ratings_by_technician.dart';
import '../../domain/usecases/reopen_from_rating.dart';
import '../followup_routes.dart';
import '../widgets/followup_by_technician/followup_by_technician_body.dart';
import '../widgets/followup_home/followup_home_body.dart';
import '../widgets/followup_rating/followup_rating_body.dart';
import '../widgets/followup_ratings/followup_ratings_body.dart';

String _starsLabel(int stars) => LocaleKeys.followupBackendStars
    .tr(namedArgs: {'count': ltrIsolate('$stars')});

String _ratingTitle(RatingRowEntity rating) => [
      TechBackendTexts.trade(rating.trade),
      rating.unitName,
    ].whereType<String>().join('، ');

/// The follow-up home with a backend (`followup_home`).
class StaffFollowupHomeScreen extends StatelessWidget {
  const StaffFollowupHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<FollowupHomeEntity>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetFollowupHome>()(compoundId)),
      surface: AppSurface.dark,
      hasTabBar: true,
      builder: (context, home, reload) {
        final low = home.lowToReview;
        return AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: FollowupHomeBody(
            staffName: StaffCompound.nameOr(
              LocaleKeys.followupHomeRoleTitle.tr(),
              languageCode: context.locale.languageCode,
            ),
            roleLine: LocaleKeys.commonRoleLine.tr(namedArgs: {
              'role': LocaleKeys.followupHomeRoleTitle.tr(),
              'post': LocaleKeys.rolesFollowupPost.tr(),
            }),
            averageRating: home.averageStars.toStringAsFixed(1),
            lowRatingCount: home.lowCount,
            reviewScoreLabel: low == null ? '' : _starsLabel(low.stars),
            reviewTitle: low == null
                ? LocaleKeys.followupBackendNoLow.tr()
                : _ratingTitle(low),
            reviewLine: low?.comment ?? low?.technicianName ?? '',
            onLowRatingsPressed: () => context.go(FollowupRoutes.ratings),
            onReviewPressed: low == null
                ? null
                : () => context.push(FollowupRoutes.homeRating(low.id)),
            onByTechnicianPressed: () =>
                context.push(FollowupRoutes.byTechnician),
          ),
        );
      },
    );
  }
}

/// «التقييمات» with a backend: all, low, high or reviewed.
class StaffFollowupRatingsScreen extends StatefulWidget {
  const StaffFollowupRatingsScreen({super.key});

  @override
  State<StaffFollowupRatingsScreen> createState() =>
      _StaffFollowupRatingsScreenState();
}

class _StaffFollowupRatingsScreenState
    extends State<StaffFollowupRatingsScreen> {
  static const List<String> _filterCodes = ['all', 'low', 'high', 'reviewed'];
  int _filterIndex = 0;

  @override
  Widget build(BuildContext context) {
    final filter = _filterCodes[_filterIndex];
    return AppLoadView<List<RatingRowEntity>>(
      key: ValueKey(filter),
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetRatings>()(
          GetRatingsParams(compoundId: compoundId, filter: filter),
        ),
      ),
      hasTabBar: true,
      builder: (context, ratings, reload) => AppScaffold(
        hasTabBar: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FollowupRatingsBody(
              filters: [
                LocaleKeys.commonAll.tr(),
                LocaleKeys.followupRatingsFilterLow.tr(),
                LocaleKeys.followupRatingsFilterHigh.tr(),
                LocaleKeys.followupRatingsFilterReviewed.tr(),
              ],
              initialFilterIndex: _filterIndex,
              onFilterSelected: (index) => setState(() => _filterIndex = index),
              ratings: [
                for (final rating in ratings)
                  FollowupRatingEntity(
                    id: rating.id,
                    icon: rating.trade == 'electricity'
                        ? AppIcons.lightbulb
                        : AppIcons.wrench,
                    title: _ratingTitle(rating),
                    technicianName: rating.technicianName ?? '',
                    score: rating.stars,
                  ),
              ],
              onRatingPressed: (rating) =>
                  context.push(FollowupRoutes.rating(rating.id)),
            ),
            if (ratings.isEmpty)
              AppStatusBody.message(
                icon: AppIcons.star,
                title: LocaleKeys.followupBackendNone.tr(),
                line: LocaleKeys.followupBackendNoneLine.tr(),
              ),
          ],
        ),
      ),
    );
  }
}

/// One rating with a backend: reopen the order (`reopen_from_rating`) or
/// close the rating (`close_rating`).
class StaffFollowupRatingScreen extends StatelessWidget {
  const StaffFollowupRatingScreen({super.key, required this.ratingId});

  final String ratingId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.followupRatingTitle.tr());
    return AppLoadView<RatingRowEntity>(
      load: () => serviceLocator<GetRating>()(ratingId),
      backRow: backRow,
      builder: (context, rating, reload) {
        final technicianName = rating.technicianName ?? '';
        final createdAt = rating.createdAt;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: FollowupRatingBody(
              score: rating.stars,
              scoreLabel: _starsLabel(rating.stars),
              comment: rating.comment ?? '',
              facts: [
                AppInfoLineData(
                  icon: AppIcons.user,
                  label: LocaleKeys.followupRatingTechnician.tr(),
                  value: technicianName,
                ),
                AppInfoLineData(
                  icon: AppIcons.wrench,
                  label: LocaleKeys.followupRatingService.tr(),
                  value: _ratingTitle(rating),
                ),
                if (createdAt != null)
                  AppInfoLineData(
                    icon: AppIcons.clock,
                    label: LocaleKeys.followupRatingFinished.tr(),
                    value: formatClock(clockOf(createdAt)),
                  ),
              ],
            ),
            pinned: rating.isPending
                ? AppPinnedActions(
                    explanation: LocaleKeys.followupRatingHint
                        .tr(namedArgs: {'name': technicianName}),
                    secondary: AppSecondaryButton(
                      label: LocaleKeys.followupRatingCloseNoReopen.tr(),
                      icon: AppIcons.check,
                      onPressed: () => send(
                        () => serviceLocator<CloseRating>()(rating.id),
                        onSuccess: (_) {
                          context.showAppMessage(
                              LocaleKeys.followupBackendClosed.tr());
                          context.pop();
                        },
                      ),
                    ),
                    primary: AppPrimaryButton(
                      label: LocaleKeys.followupRatingReopen.tr(),
                      icon: AppIcons.rotateCcw,
                      isLoading: isBusy,
                      onPressed: () => send(
                        () => serviceLocator<ReopenFromRating>()(rating.id),
                        onSuccess: (_) {
                          context.showAppMessage(
                              LocaleKeys.followupBackendReopened.tr());
                          context.pop();
                        },
                      ),
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }
}

/// «حسب الفني» with a backend (`ratings_by_technician`).
class StaffFollowupByTechnicianScreen extends StatefulWidget {
  const StaffFollowupByTechnicianScreen({super.key});

  @override
  State<StaffFollowupByTechnicianScreen> createState() =>
      _StaffFollowupByTechnicianScreenState();
}

class _StaffFollowupByTechnicianScreenState
    extends State<StaffFollowupByTechnicianScreen> {
  static const List<String> _periods = ['month', 'three_months'];
  int _periodIndex = 0;

  @override
  Widget build(BuildContext context) {
    final period = _periods[_periodIndex];
    final backRow =
        AppBackRow(title: LocaleKeys.followupByTechnicianTitle.tr());
    return AppLoadView<List<TechnicianScoreEntity>>(
      key: ValueKey(period),
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetRatingsByTechnician>()(
          GetRatingsByTechnicianParams(compoundId: compoundId, period: period),
        ),
      ),
      backRow: backRow,
      builder: (context, technicians, reload) => AppScaffold(
        backRow: backRow,
        body: FollowupByTechnicianBody(
          periods: [
            LocaleKeys.followupByTechnicianThisMonth.tr(),
            LocaleKeys.followupByTechnicianLast3Months.tr(),
          ],
          initialPeriodIndex: _periodIndex,
          onPeriodSelected: (index) => setState(() => _periodIndex = index),
          technicians: [
            for (final technician in technicians)
              FollowupTechnicianScoreEntity(
                letter: firstLetter(technician.name),
                name: technician.name,
                line: LocaleKeys.followupBackendRatingsCount.tr(namedArgs: {
                  'count': ltrIsolate('${technician.ratingCount}'),
                }),
                average: technician.averageStars.toStringAsFixed(1),
              ),
          ],
        ),
      ),
    );
  }
}
