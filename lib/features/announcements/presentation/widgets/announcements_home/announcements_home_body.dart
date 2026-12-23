import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_home_header.dart';
import '../../../../../core/widgets/app_lime_tile.dart';
import '../../../../../core/widgets/app_lime_tile_pair.dart';
import '../../../../../core/widgets/app_list_row_card.dart'; //
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_spaced_column.dart'; //
import '../../../../../core/widgets/app_top_sheet.dart';
import '../../../domain/entities/announcements_post_entity.dart'; //

class AnnouncementsHomeBody extends StatelessWidget {
  const AnnouncementsHomeBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.scheduledCount,
    required this.readRate,
    required this.posts, //
    this.onScheduledPressed,
    this.onReadRatePressed, //
    this.onPostPressed, //
    this.onSeeAllPressed, //
    this.onNotificationsPressed, //
    this.onNewPressed,
  });

  final String staffName;
  final String roleLine;
  final int scheduledCount;
  final String readRate;
  final List<AnnouncementsPostEntity> posts; //
  final VoidCallback? onScheduledPressed;
  final VoidCallback? onReadRatePressed; //
  final ValueChanged<AnnouncementsPostEntity>? onPostPressed; //
  final VoidCallback? onSeeAllPressed; //
  final VoidCallback? onNotificationsPressed; //
  final VoidCallback? onNewPressed;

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
                onNotificationsPressed: onNotificationsPressed, //
              ),
              Gap.h24,
              AppLimeTilePair(
                startTile: AppLimeTile(
                  number: '$scheduledCount',
                  label: LocaleKeys.announcementsHomeScheduled.tr(),
                  onTap: onScheduledPressed,
                ),
                endTile: AppLimeTile( //
                    number: readRate, //
                    label: LocaleKeys.announcementsHomeReadRate.tr(), //
                    onTap: onReadRatePressed), //
              ),
            ],
          ),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Gap.h20, //
              AppPrimaryButton(
                  label: LocaleKeys.announcementsHomeNew.tr(),
                  icon: AppIcons.plus,
                  onPressed: onNewPressed),
              AppSectionHeader( //
                title: LocaleKeys.announcementsHomeLatestPublished.tr(), //
                linkLabel: LocaleKeys.commonViewAll.tr(), //
                onLinkPressed: onSeeAllPressed, //
              ), //
              if (posts.isEmpty) //
                AppListRowCard( //
                  icon: AppIcons.megaphone, //
                  title: LocaleKeys.announcementsHomeNoPublished.tr(), //
                  showsChevron: false, //
                ) //
              else //
                AppSpacedColumn( //
                  children: [ //
                    for (final post in posts) //
                      AppListRowCard( //
                        icon: post.icon, //
                        title: post.title, //
                        subtitle: post.line, //
                        onTap: onPostPressed == null //
                            ? null //
                            : () => onPostPressed!(post), //
                      ), //
                  ], //
                ), //
            ],
          ),
        ),
      ],
    );
  }
}
