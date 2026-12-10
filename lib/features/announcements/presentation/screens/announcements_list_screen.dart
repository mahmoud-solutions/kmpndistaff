import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/announcements_post_entity.dart';
import '../widgets/announcements_list/announcements_list_body.dart';

class AnnouncementsListScreen extends StatelessWidget {
  const AnnouncementsListScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.announcementsListPublished.tr(),
        LocaleKeys.announcementsListScheduled.tr(),
        LocaleKeys.announcementsListDrafts.tr(),
      ];

  List<AnnouncementsPostEntity> get _posts => [
        AnnouncementsPostEntity(
          id: 'elevators',
          icon: AppIcons.wrench,
          title: LocaleKeys.announcementsSampleElevators.tr(),
          line: LocaleKeys.announcementsSampleElevatorsLine.tr(),
        ),
        AnnouncementsPostEntity(
          id: 'family-day',
          icon: AppIcons.partyPopper,
          title: LocaleKeys.announcementsSampleFamilyDay.tr(),
          line: LocaleKeys.announcementsSampleFamilyDayLine.tr(),
        ),
        AnnouncementsPostEntity(
          id: 'dues-reminder',
          icon: AppIcons.bell,
          title: LocaleKeys.announcementsSampleDuesReminder.tr(),
          line: LocaleKeys.announcementsSampleDuesReminderLine.tr(),
        ),
        AnnouncementsPostEntity(
          id: 'last-water-cut',
          icon: AppIcons.droplets,
          title: LocaleKeys.announcementsSampleLastWaterCut.tr(),
          line: LocaleKeys.announcementsSampleLastWaterCutLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: AnnouncementsListBody(filters: _filters, posts: _posts),
    );
  }
}
