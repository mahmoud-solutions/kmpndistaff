import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../announcements_routes.dart';
import '../widgets/announcements_home/announcements_home_body.dart';

class AnnouncementsHomeScreen extends StatelessWidget {
  const AnnouncementsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: AnnouncementsHomeBody(
        staffName: LocaleKeys.rolesAnnouncementsStaff.tr(),
        roleLine: LocaleKeys.announcementsHomeRoleTitle.tr(),
        scheduledCount: 2,
        readRate: ltrIsolate('84%'),
        nextTime: LocaleKeys.announcementsSampleTodayAt
            .tr(namedArgs: {'time': formatClock('18:00')}),
        nextTitle: LocaleKeys.announcementsSampleWaterCut.tr(),
        nextLine: LocaleKeys.announcementsSampleAllResidentsLine
            .tr(namedArgs: {'count': '1240'}),
        onScheduledPressed: () => context.go(AnnouncementsRoutes.posts),
        onPublishNowPressed: () {},
        onNewPressed: () => context.push(AnnouncementsRoutes.newAnnouncement),
      ),
    );
  }
}
