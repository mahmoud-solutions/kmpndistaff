import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/presentation/selection_cubit.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_search.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/widgets/app_action_card.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_backend_action.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_icon_label.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_info_list.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_star_rating.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';
import 'package:kmpndi_staff/features/tech/presentation/backend/tech_backend_texts.dart';

/// Everything the Followup feature needs, created on first use.
void registerFollowupFeature() {
  serviceLocator
    ..registerLazySingleton<FollowupRemoteDataSource>(
      () => FollowupRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<FollowupRepository>(
      () => FollowupRepositoryImpl(serviceLocator<FollowupRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetFollowupHome(serviceLocator<FollowupRepository>()))
    ..registerLazySingleton(
        () => GetRatings(serviceLocator<FollowupRepository>()))
    ..registerLazySingleton(
        () => GetRating(serviceLocator<FollowupRepository>()))
    ..registerLazySingleton(
        () => GetRatingsByTechnician(serviceLocator<FollowupRepository>()))
    ..registerLazySingleton(
        () => CloseRating(serviceLocator<FollowupRepository>()))
    ..registerLazySingleton(
        () => ReopenFromRating(serviceLocator<FollowupRepository>()));
}

/// A row of `ratings_list` (or `rating_detail`).
class RatingRowEntity extends Equatable {
  const RatingRowEntity({
    required this.id,
    required this.stars,
    this.workOrderId,
    this.comment,
    this.isLow = false,
    this.reviewState,
    this.technicianName,
    this.trade,
    this.unitName,
    this.createdAt,
  });

  final String id;
  final int stars;
  final String? workOrderId;
  final String? comment;
  final bool isLow;

  /// pending, reopened, closed_without_reopen…
  final String? reviewState;
  final String? technicianName;
  final String? trade;
  final String? unitName;
  final DateTime? createdAt;

  bool get isPending => reviewState == null || reviewState == 'pending';

  @override
  List<Object?> get props => [id, stars, reviewState];
}

/// `followup_home`.
class FollowupHomeEntity extends Equatable {
  const FollowupHomeEntity({
    this.averageStars = 0,
    this.lowCount = 0,
    this.lowToReview,
  });

  final double averageStars;
  final int lowCount;
  final RatingRowEntity? lowToReview;

  @override
  List<Object?> get props => [averageStars, lowCount, lowToReview];
}

/// A row of `ratings_by_technician`.
class TechnicianScoreEntity extends Equatable {
  const TechnicianScoreEntity({
    required this.name,
    required this.averageStars,
    required this.ratingCount,
  });

  final String name;
  final double averageStars;
  final int ratingCount;

  @override
  List<Object?> get props => [name, averageStars, ratingCount];
}

class FollowupRatingEntity {
  const FollowupRatingEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.technicianName,
    required this.score,
  });

  final String id;
  final IconData icon;
  final String title;
  final String technicianName;
  final int score;
}

class FollowupTechnicianScoreEntity {
  const FollowupTechnicianScoreEntity({
    required this.letter,
    required this.name,
    required this.line,
    required this.average,
  });

  final String letter;
  final String name;
  final String line;
  final String average;
}

abstract interface class FollowupRepository {
  /// followup_home figures.
  ResultFuture<FollowupHomeEntity> getHome(int compoundId);

  /// ratings_list: all, low, high or reviewed.
  ResultFuture<List<RatingRowEntity>> getRatings(
      {required int compoundId, required String filter});

  /// rating_detail.
  ResultFuture<RatingRowEntity> getRating(String ratingId);

  /// ratings_by_technician: month or three_months.
  ResultFuture<List<TechnicianScoreEntity>> getByTechnician(
      {required int compoundId, required String period});

  /// close_rating without reopening.
  ResultVoid closeRating(String ratingId);

  /// reopen_from_rating for the same technician.
  ResultVoid reopenFromRating(String ratingId);
}

/// close_rating without reopening.
class CloseRating extends UseCase<void, String> {
  const CloseRating(this._repository);

  final FollowupRepository _repository;

  @override
  ResultVoid call(String params) => _repository.closeRating(params);
}

/// followup_home figures.
class GetFollowupHome extends UseCase<FollowupHomeEntity, int> {
  const GetFollowupHome(this._repository);

  final FollowupRepository _repository;

  @override
  ResultFuture<FollowupHomeEntity> call(int params) =>
      _repository.getHome(params);
}

/// rating_detail.
class GetRating extends UseCase<RatingRowEntity, String> {
  const GetRating(this._repository);

  final FollowupRepository _repository;

  @override
  ResultFuture<RatingRowEntity> call(String params) =>
      _repository.getRating(params);
}

class GetRatingsParams extends Equatable {
  const GetRatingsParams({
    required this.compoundId,
    required this.filter,
  });

  final int compoundId;
  final String filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// ratings_list: all, low, high or reviewed.
class GetRatings extends UseCase<List<RatingRowEntity>, GetRatingsParams> {
  const GetRatings(this._repository);

  final FollowupRepository _repository;

  @override
  ResultFuture<List<RatingRowEntity>> call(GetRatingsParams params) =>
      _repository.getRatings(
          compoundId: params.compoundId, filter: params.filter);
}

class GetRatingsByTechnicianParams extends Equatable {
  const GetRatingsByTechnicianParams({
    required this.compoundId,
    required this.period,
  });

  final int compoundId;
  final String period;

  @override
  List<Object?> get props => [compoundId, period];
}

/// ratings_by_technician: month or three_months.
class GetRatingsByTechnician
    extends UseCase<List<TechnicianScoreEntity>, GetRatingsByTechnicianParams> {
  const GetRatingsByTechnician(this._repository);

  final FollowupRepository _repository;

  @override
  ResultFuture<List<TechnicianScoreEntity>> call(
          GetRatingsByTechnicianParams params) =>
      _repository.getByTechnician(
          compoundId: params.compoundId, period: params.period);
}

/// reopen_from_rating for the same technician.
class ReopenFromRating extends UseCase<void, String> {
  const ReopenFromRating(this._repository);

  final FollowupRepository _repository;

  @override
  ResultVoid call(String params) => _repository.reopenFromRating(params);
}

/// Calls of the Followup feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class FollowupRemoteDataSource {
  Future<FollowupHomeEntity> getHome(int compoundId);

  Future<List<RatingRowEntity>> getRatings(
      {required int compoundId, required String filter});

  Future<RatingRowEntity> getRating(String ratingId);

  Future<List<TechnicianScoreEntity>> getByTechnician(
      {required int compoundId, required String period});

  Future<void> closeRating(String ratingId);

  Future<void> reopenFromRating(String ratingId);
}

/// Section W4-03 of the API guide (ratings and their review).
class FollowupRemoteDataSourceImpl implements FollowupRemoteDataSource {
  FollowupRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  static double _double(Object? value) => switch (value) {
        final num number => number.toDouble(),
        final String text => double.tryParse(text) ?? 0,
        _ => 0,
      };

  static RatingRowEntity _ratingOf(DataMap json) => RatingRowEntity(
        id: json.findFirstString(const ['id', 'rating_id'], maxDepth: 0) ?? '',
        stars: json.findFirstInt(const ['stars'], maxDepth: 1) ?? 0,
        workOrderId: json.findFirstString(const ['work_order_id']),
        comment: json.findFirstString(const ['comment']),
        isLow: json.readBoolOrDefault('is_low'),
        reviewState: json.findFirstString(const ['review_state']),
        technicianName: json.findFirstString(const [
          'technician_first_name_a',
          'technician_first_name',
          'technician_name',
          'first_name_a',
          'first_name',
        ]),
        trade: json.findFirstString(const ['trade']),
        unitName: json.findFirstString(const ['unit_name']),
        createdAt: json.findFirstLocalDateTime(const ['created_at']),
      );

  @override
  Future<FollowupHomeEntity> getHome(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'followup_home',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    final low = json.readMapOrNull('low_to_review');
    return FollowupHomeEntity(
      averageStars: _double(json['average_stars']),
      lowCount: json.readIntOrNull('low_count') ?? 0,
      lowToReview: low == null || low.isEmpty ? null : _ratingOf(low),
    );
  }

  @override
  Future<List<RatingRowEntity>> getRatings({
    required int compoundId,
    required String filter,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('ratings_list', {
      'p_compound_id': compoundId,
      'p_filter': filter,
    });
    return rows.map(_ratingOf).toList(growable: false);
  }

  @override
  Future<RatingRowEntity> getRating(String ratingId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'rating_detail',
          {'p_rating_id': ratingId},
        ) ??
        const <String, dynamic>{};
    return _ratingOf({...json, 'id': ratingId});
  }

  @override
  Future<List<TechnicianScoreEntity>> getByTechnician({
    required int compoundId,
    required String period,
  }) async {
    final rows =
        await _rpc.callRpcFunctionReturningList('ratings_by_technician', {
      'p_compound_id': compoundId,
      'p_period': period,
    });
    return [
      for (final row in rows)
        TechnicianScoreEntity(
          name: row.readStringOrNull('first_name_a') ??
              row.readStringOrDefault('first_name'),
          averageStars: _double(row['average_stars']),
          ratingCount: row.readIntOrNull('rating_count') ?? 0,
        ),
    ];
  }

  @override
  Future<void> closeRating(String ratingId) =>
      _rpc.callRpcFunction('close_rating', {'p_rating_id': ratingId});

  @override
  Future<void> reopenFromRating(String ratingId) =>
      _rpc.callRpcFunction('reopen_from_rating', {'p_rating_id': ratingId});
}

class FollowupRepositoryImpl implements FollowupRepository {
  FollowupRepositoryImpl(this._remote);

  final FollowupRemoteDataSource _remote;

  @override
  ResultFuture<FollowupHomeEntity> getHome(int compoundId) =>
      runAndCatchFailure(() => _remote.getHome(compoundId));

  @override
  ResultFuture<List<RatingRowEntity>> getRatings(
          {required int compoundId, required String filter}) =>
      runAndCatchFailure(
          () => _remote.getRatings(compoundId: compoundId, filter: filter));

  @override
  ResultFuture<RatingRowEntity> getRating(String ratingId) =>
      runAndCatchFailure(() => _remote.getRating(ratingId));

  @override
  ResultFuture<List<TechnicianScoreEntity>> getByTechnician(
          {required int compoundId, required String period}) =>
      runAndCatchFailure(() =>
          _remote.getByTechnician(compoundId: compoundId, period: period));

  @override
  ResultVoid closeRating(String ratingId) =>
      runAndCatchFailure(() => _remote.closeRating(ratingId));

  @override
  ResultVoid reopenFromRating(String ratingId) =>
      runAndCatchFailure(() => _remote.reopenFromRating(ratingId));
}

abstract final class FollowupRoutes {
  static const String home = '/followup/home';
  static const String ratings = '/followup/ratings';
  static const String byTechnicianSegment = 'by-technician';
  static const String byTechnician = '$home/$byTechnicianSegment';
  static const String idParam = 'id';
  static const String ratingSegment = 'rating/:$idParam';

  static String homeRating(String id) => '$home/rating/$id';

  static String rating(String id) => '$ratings/rating/$id';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffFollowupHomeScreen()
            : const FollowupHomeScreen();
      case 'ratings':
        return AppEnv.hasBackend
            ? const StaffFollowupRatingsScreen()
            : const FollowupRatingsScreen();
      case 'more':
        return const FollowupMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'home' => [
          _ratingRoute(rootNavigatorKey),
          GoRoute(
            path: byTechnicianSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffFollowupByTechnicianScreen()
                : const FollowupByTechnicianScreen(),
          ),
        ],
      'ratings' => [_ratingRoute(rootNavigatorKey)],
      _ => const [],
    };
  }

  static GoRoute _ratingRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: ratingSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? StaffFollowupRatingScreen(
                ratingId: state.pathParameters[idParam] ?? '')
            : FollowupRatingScreen(
                ratingId: state.pathParameters[idParam] ?? ''),
      );
}

class FollowupByTechnicianScreen extends StatelessWidget {
  const FollowupByTechnicianScreen({super.key});

  List<String> get _periods => [
        LocaleKeys.followupByTechnicianThisMonth.tr(),
        LocaleKeys.followupByTechnicianLast3Months.tr(),
      ];

  List<FollowupTechnicianScoreEntity> get _technicians => [
        FollowupTechnicianScoreEntity(
          letter: LocaleKeys.followupSampleKarimLetter.tr(),
          name: LocaleKeys.followupSampleKarimName.tr(),
          line: LocaleKeys.followupSampleKarimLine.tr(),
          average: '3.9',
        ),
        FollowupTechnicianScoreEntity(
          letter: LocaleKeys.followupSampleTamerLetter.tr(),
          name: LocaleKeys.followupSampleTamerName.tr(),
          line: LocaleKeys.followupSampleTamerLine.tr(),
          average: '4.1',
        ),
        FollowupTechnicianScoreEntity(
          letter: LocaleKeys.followupSampleAhmedLetter.tr(),
          name: LocaleKeys.followupSampleAhmedName.tr(),
          line: LocaleKeys.followupSampleAhmedLine.tr(),
          average: '4.4',
        ),
        FollowupTechnicianScoreEntity(
          letter: LocaleKeys.followupSampleMohamedLetter.tr(),
          name: LocaleKeys.followupSampleMohamedName.tr(),
          line: LocaleKeys.followupSampleMohamedLine.tr(),
          average: '4.7',
        ),
        FollowupTechnicianScoreEntity(
          letter: LocaleKeys.followupSampleHassanLetter.tr(),
          name: LocaleKeys.followupSampleHassanName.tr(),
          line: LocaleKeys.followupSampleHassanLine.tr(),
          average: '4.8',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.followupByTechnicianTitle.tr()),
      body: FollowupByTechnicianBody(
          periods: _periods, technicians: _technicians),
    );
  }
}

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

class FollowupMoreScreen extends StatelessWidget {
  const FollowupMoreScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.logOut,
      title: LocaleKeys.commonSignOutTitle.tr(),
      message: LocaleKeys.commonSignOutLine.tr(),
      confirmLabel: LocaleKeys.commonSignOut.tr(),
      confirmIcon: AppIcons.logOut,
    );
    if (isConfirmed && context.mounted) {
      await StaffEntryNavigation.signOutAndLeave(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.light,
      hasTabBar: true,
      body: FollowupMoreBody(
        onSignOutPressed: () => _signOut(context),
      ),
    );
  }
}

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

class StaffFollowupRatingsScreen extends StatelessWidget {
  const StaffFollowupRatingsScreen({super.key});

  static const List<String> _filterCodes = ['all', 'low', 'high', 'reviewed'];

  static ResultFuture<Map<String, List<RatingRowEntity>>> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final code in _filterCodes)
            serviceLocator<GetRatings>()(
                GetRatingsParams(compoundId: compoundId, filter: code)),
        ]);
        final lists = <String, List<RatingRowEntity>>{};
        for (var i = 0; i < results.length; i++) {
          final failure = results[i].getLeft().toNullable();
          if (failure != null) return Left(failure);
          lists[_filterCodes[i]] = results[i].getOrElse((_) => const []);
        }
        return Right(lists);
      });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<Map<String, List<RatingRowEntity>>>(
      load: _loadAll,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final ratings =
                lists[_filterCodes[filterIndex]] ?? const <RatingRowEntity>[];
            String labelOf(String text, String code) =>
                '$text ${ltrIsolate('${(lists[code] ?? const []).length}')}';
            return AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FollowupRatingsBody(
                    filters: [
                      labelOf(LocaleKeys.commonAll.tr(), 'all'),
                      labelOf(LocaleKeys.followupRatingsFilterLow.tr(), 'low'),
                      labelOf(
                          LocaleKeys.followupRatingsFilterHigh.tr(), 'high'),
                      labelOf(LocaleKeys.followupRatingsFilterReviewed.tr(),
                          'reviewed'),
                    ],
                    initialFilterIndex: filterIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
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
                    onRatingPressed: (rating) async {
                      await context.push(FollowupRoutes.rating(rating.id));
                      await reload();
                    },
                  ),
                  if (ratings.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.star,
                      title: LocaleKeys.followupBackendNone.tr(),
                      line: LocaleKeys.followupBackendNoneLine.tr(),
                    ),
                ],
              ),
            );
          },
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

class StaffFollowupByTechnicianScreen extends StatelessWidget {
  const StaffFollowupByTechnicianScreen({super.key});

  static const List<String> _periods = ['month', 'three_months'];

  static ResultFuture<Map<String, List<TechnicianScoreEntity>>> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final period in _periods)
            serviceLocator<GetRatingsByTechnician>()(
                GetRatingsByTechnicianParams(
                    compoundId: compoundId, period: period)),
        ]);
        final lists = <String, List<TechnicianScoreEntity>>{};
        for (var i = 0; i < results.length; i++) {
          final failure = results[i].getLeft().toNullable();
          if (failure != null) return Left(failure);
          lists[_periods[i]] = results[i].getOrElse((_) => const []);
        }
        return Right(lists);
      });

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.followupByTechnicianTitle.tr());
    return AppLoadView<Map<String, List<TechnicianScoreEntity>>>(
      load: _loadAll,
      backRow: backRow,
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, periodIndex) {
            final technicians = lists[_periods[periodIndex]] ??
                const <TechnicianScoreEntity>[];
            return AppScaffold(
              backRow: backRow,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FollowupByTechnicianBody(
                    periods: [
                      LocaleKeys.followupByTechnicianThisMonth.tr(),
                      LocaleKeys.followupByTechnicianLast3Months.tr(),
                    ],
                    initialPeriodIndex: periodIndex,
                    onPeriodSelected: context.read<SelectionCubit>().select,
                    technicians: [
                      for (final technician in technicians)
                        FollowupTechnicianScoreEntity(
                          letter: firstLetter(technician.name),
                          name: technician.name,
                          line: LocaleKeys.followupBackendRatingsCount
                              .tr(namedArgs: {
                            'count': ltrIsolate('${technician.ratingCount}'),
                          }),
                          average: technician.averageStars.toStringAsFixed(1),
                        ),
                    ],
                  ),
                  if (technicians.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.star,
                      title: LocaleKeys.followupBackendNone.tr(),
                      line: LocaleKeys.followupBackendNoneLine.tr(),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class FollowupAverageWidget extends StatelessWidget {
  const FollowupAverageWidget({super.key, required this.average});

  final String average;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppIconLabel(
      label: ltrIsolate(average),
      icon: AppIcons.star,
      style: AppTextStyles.rowTitle,
      color: palette.text,
      iconColor: palette.iconPlain,
      iconSize: AppSizes.iconSmall,
      gap: Gap.w4,
    );
  }
}

class FollowupByTechnicianBody extends StatelessWidget {
  const FollowupByTechnicianBody(
      {super.key,
      required this.periods,
      required this.technicians,
      this.initialPeriodIndex = 0,
      this.onPeriodSelected});

  final List<String> periods;
  final List<FollowupTechnicianScoreEntity> technicians;
  final int initialPeriodIndex;
  final ValueChanged<int>? onPeriodSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
            labels: periods,
            initialIndex: initialPeriodIndex,
            onSelected: onPeriodSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final technician in technicians)
                AppListRowCard(
                  letter: technician.letter,
                  title: technician.name,
                  subtitle: technician.line,
                  trailing: FollowupAverageWidget(average: technician.average),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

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

class FollowupMoreBody extends StatelessWidget {
  const FollowupMoreBody({super.key, this.onSignOutPressed});

  final VoidCallback? onSignOutPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(title: LocaleKeys.commonMore.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSecondaryButton(
            label: LocaleKeys.commonSignOut.tr(),
            icon: AppIcons.logOut,
            onPressed: onSignOutPressed,
          ),
        ),
      ],
    );
  }
}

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

class FollowupRatingsBody extends StatelessWidget {
  const FollowupRatingsBody(
      {super.key,
      required this.filters,
      required this.ratings,
      this.onRatingPressed,
      this.initialFilterIndex = 0,
      this.onFilterSelected});

  final List<String> filters;
  final List<FollowupRatingEntity> ratings;
  final ValueChanged<FollowupRatingEntity>? onRatingPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.followupRatingsTitle.tr(),
            subtitle: LocaleKeys.followupRatingsSubtitle.tr()),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final rating in ratings)
                AppListRowCard(
                  icon: rating.icon,
                  title: rating.title,
                  subtitle: rating.technicianName,
                  trailing: AppStatusChip(
                    icon: AppIcons.star,
                    label: LocaleKeys.followupRatingsScore
                        .tr(namedArgs: {'score': '${rating.score}'}),
                  ),
                  onTap: onRatingPressed == null
                      ? null
                      : () => onRatingPressed!(rating),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
