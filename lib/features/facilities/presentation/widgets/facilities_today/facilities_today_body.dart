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

class FacilitiesTodayBody extends StatelessWidget {
  const FacilitiesTodayBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.todayBookingsCount,
    required this.inPoolCount,
    required this.startsIn,
    required this.nextTitle,
    required this.nextLine,
    this.onTodayBookingsPressed,
    this.onInPoolPressed,
    this.onCheckInPressed,
    this.onScanPressed,
  });

  final String staffName;
  final String roleLine;
  final int todayBookingsCount;
  final int inPoolCount;
  final String startsIn;
  final String nextTitle;
  final String nextLine;
  final VoidCallback? onTodayBookingsPressed;
  final VoidCallback? onInPoolPressed;
  final VoidCallback? onCheckInPressed;
  final VoidCallback? onScanPressed;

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
                  number: '$todayBookingsCount',
                  label: LocaleKeys.facilitiesTodayTodayBookings.tr(),
                  onTap: onTodayBookingsPressed,
                ),
                endTile: AppLimeTile(
                  number: '$inPoolCount',
                  label: LocaleKeys.facilitiesTodayInPool.tr(),
                  onTap: onInPoolPressed,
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
              AppSectionHeader(
                  title: LocaleKeys.facilitiesTodayStartsSoon.tr()),
              AppActionCard(
                chipIcon: AppIcons.clock,
                chipLabel: startsIn,
                title: nextTitle,
                line: nextLine,
                buttonLabel: LocaleKeys.facilitiesTodayCheckIn.tr(),
                onPressed: onCheckInPressed,
              ),
              Gap.h12,
              AppPrimaryButton(
                label: LocaleKeys.facilitiesTodayScanCode.tr(),
                icon: AppIcons.scanLine,
                onPressed: onScanPressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
