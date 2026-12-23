import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/presentation/selection_cubit.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/announcement_backend_entities.dart';
import '../../domain/entities/announcements_post_entity.dart';
import '../../domain/usecases/get_announcements.dart';
import '../../domain/usecases/get_announcements_home.dart';
import '../announcements_routes.dart';
import '../widgets/announcements_home/announcements_home_body.dart';
import '../widgets/announcements_list/announcements_list_body.dart';

IconData _iconOfType(String type) => switch (type) {
      'alert' => AppIcons.triangleAlert,
      'event' => AppIcons.partyPopper,
      'maintenance' => AppIcons.wrench,
      _ => AppIcons.megaphone,
    };

class StaffAnnouncementsHomeScreen extends StatelessWidget {
  const StaffAnnouncementsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<AnnouncementsHomeEntity>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetAnnouncementsHome>()(compoundId)),
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1), //
      builder: (context, home, reload) {
        final languageCode = context.locale.languageCode; //
        return AppScaffold( //
            surface: AppSurface.dark,
            hasTabBar: true,
            extendsBehindStatusBar: true,
            body: AnnouncementsHomeBody(
              staffName: StaffCompound.nameOr(
                LocaleKeys.announcementsHomeRoleTitle.tr(),
                languageCode: context.locale.languageCode,
              ),
              roleLine: LocaleKeys.announcementsHomeRoleTitle.tr(),
              scheduledCount: home.scheduledCount,
              readRate: ltrIsolate('${home.readRate}%'),
              posts: [ //
                for (final row in home.recentPublished) //
                  AnnouncementsPostEntity( //
                    id: '${row.id}', //
                    icon: _iconOfType(row.typeCode), //
                    title: row.subject, //
                    line: StaffAnnouncementsListScreen._lineOf( //
                        row, AnnouncementsFilter.published, languageCode), //
                  ), //
              ], //
              onScheduledPressed: () => //
                  context.go(AnnouncementsRoutes.scheduledPosts), //
              onReadRatePressed: () async { //
                await context.push(AnnouncementsRoutes.readRate); //
                await reload(); //
              }, //
              onSeeAllPressed: () => context.go(AnnouncementsRoutes.posts), //
              onNotificationsPressed: () => //
                  context.push(AnnouncementsRoutes.notifications), //
              onPostPressed: (post) async { //
                await context.push( //
                    AnnouncementsRoutes.homeDetail(int.parse(post.id))); //
                await reload(); //
              }, //
              onNewPressed: () async {
                await context.push(AnnouncementsRoutes.newAnnouncement);
                await reload();
              },
            ),
        ); //
      },
    );
  }
}

class StaffAnnouncementsListScreen extends StatelessWidget {
  const StaffAnnouncementsListScreen( //
      {super.key, this.initialFilterIndex = 0}); //

  final int initialFilterIndex; //

  static ResultFuture<Map<AnnouncementsFilter, List<AnnouncementRowEntity>>>
      _loadAll() => StaffCompound.run((compoundId) async {
            final results = await Future.wait([
              for (final filter in AnnouncementsFilter.values)
                serviceLocator<GetAnnouncements>()(
                  GetAnnouncementsParams(
                      compoundId: compoundId, filter: filter),
                ),
            ]);
            final lists =
                <AnnouncementsFilter, List<AnnouncementRowEntity>>{};
            for (var i = 0; i < results.length; i++) {
              final failure = results[i].getLeft().toNullable();
              if (failure != null) return Left(failure);
              lists[AnnouncementsFilter.values[i]] =
                  results[i].getOrElse((_) => const []);
            }
            return Right(lists);
          });

  static String _lineOf(
    AnnouncementRowEntity row,
    AnnouncementsFilter filter,
    String languageCode,
  ) {
    final sendAt = row.sendAt;
    return switch (filter) {
      AnnouncementsFilter.published =>
        LocaleKeys.announcementsBackendLine.tr(namedArgs: {
          'audience': LocaleKeys.announcementsBackendPeople
              .tr(namedArgs: {'count': ltrIsolate('${row.recipientCount}')}),
          'rate': ltrIsolate('${row.readRate}%'),
        }),
      AnnouncementsFilter.scheduled => sendAt == null
          ? ''
          : LocaleKeys.announcementsBackendScheduledAt.tr(namedArgs: {
              'time': '${dayAndDateOf(sendAt, languageCode)} '
                  '${formatClock(clockOf(sendAt))}',
            }),
      AnnouncementsFilter.drafts => LocaleKeys.announcementsListDrafts.tr(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return AppLoadView<Map<AnnouncementsFilter, List<AnnouncementRowEntity>>>(
      load: _loadAll,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(initialFilterIndex), //
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final filter = AnnouncementsFilter.values[filterIndex];
            final rows = lists[filter] ?? const <AnnouncementRowEntity>[];
            String labelOf(String text, AnnouncementsFilter of) =>
                '$text ${ltrIsolate('${(lists[of] ?? const []).length}')}';
            return AppBackendAction(
              builder: (context, isBusy, send) => AppScaffold(
                hasTabBar: true,
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnnouncementsListBody(
                      filters: [
                        labelOf(LocaleKeys.announcementsListPublished.tr(),
                            AnnouncementsFilter.published),
                        labelOf(LocaleKeys.announcementsListScheduled.tr(),
                            AnnouncementsFilter.scheduled),
                        labelOf(LocaleKeys.announcementsListDrafts.tr(),
                            AnnouncementsFilter.drafts),
                      ],
                      initialFilterIndex: filterIndex,
                      onFilterSelected: context.read<SelectionCubit>().select,
                      posts: [
                        for (final row in rows)
                          AnnouncementsPostEntity(
                            id: '${row.id}',
                            icon: _iconOfType(row.typeCode),
                            title: row.subject,
                            line: _lineOf(row, filter, languageCode),
                          ),
                      ],
                      onPostPressed: (post) async { //
                        await context.push(AnnouncementsRoutes.postDetail( //
                            int.parse(post.id))); //
                        await reload(); //
                      }, //
                    ),
                    if (rows.isEmpty)
                      AppStatusBody.message(
                        icon: AppIcons.megaphone,
                        title: LocaleKeys.announcementsBackendNone.tr(),
                        line: LocaleKeys.announcementsBackendNoneLine.tr(),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
