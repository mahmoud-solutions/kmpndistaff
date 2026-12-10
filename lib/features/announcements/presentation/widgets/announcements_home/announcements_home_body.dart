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
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_top_sheet.dart';

class AnnouncementsHomeBody extends StatelessWidget {
  const AnnouncementsHomeBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.scheduledCount,
    required this.readRate,
    required this.nextTime,
    required this.nextTitle,
    required this.nextLine,
    this.onScheduledPressed,
    this.onPublishNowPressed,
    this.onNewPressed,
  });

  final String staffName;
  final String roleLine;
  final int scheduledCount;
  final String readRate;
  final String nextTime;
  final String nextTitle;
  final String nextLine;
  final VoidCallback? onScheduledPressed;
  final VoidCallback? onPublishNowPressed;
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
                onNotificationsPressed: () {},
              ),
              Gap.h24,
              AppLimeTilePair(
                startTile: AppLimeTile(
                  number: '$scheduledCount',
                  label: LocaleKeys.announcementsHomeScheduled.tr(),
                  onTap: onScheduledPressed,
                ),
                endTile: AppLimeTile(
                    number: readRate,
                    label: LocaleKeys.announcementsHomeReadRate.tr()),
              ),
            ],
          ),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(
                  title: LocaleKeys.announcementsHomePublishingSoon.tr()),
              AppActionCard(
                chipIcon: AppIcons.clock,
                chipLabel: nextTime,
                title: nextTitle,
                line: nextLine,
                buttonLabel: LocaleKeys.announcementsHomePublishNow.tr(),
                onPressed: onPublishNowPressed,
              ),
              Gap.h12,
              AppPrimaryButton(
                  label: LocaleKeys.announcementsHomeNew.tr(),
                  icon: AppIcons.plus,
                  onPressed: onNewPressed),
            ],
          ),
        ),
      ],
    );
  }
}
