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
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_top_sheet.dart';

class PlannerHomeBody extends StatelessWidget {
  const PlannerHomeBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.inProgressCount,
    required this.waitingPartCount,
    required this.decisionTitle,
    required this.decisionLine,
    this.onInProgressPressed,
    this.onDecidePressed,
    this.onNewTaskPressed,
    this.onWaitingPartPressed,
    this.onNotificationsPressed,
    this.hasUnreadNotifications = false,
  });

  final String staffName;
  final String roleLine;
  final int inProgressCount;
  final int waitingPartCount;
  final String decisionTitle;
  final String decisionLine;
  final VoidCallback? onInProgressPressed;
  final VoidCallback? onDecidePressed;
  final VoidCallback? onNewTaskPressed;
  final VoidCallback? onWaitingPartPressed;
  final VoidCallback? onNotificationsPressed;
  final bool hasUnreadNotifications;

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
                onNotificationsPressed: onNotificationsPressed,
                hasUnreadNotifications: hasUnreadNotifications,
              ),
              Gap.h24,
              AppLimeTilePair(
                startTile: AppLimeTile(
                  number: ltrIsolate('$inProgressCount'),
                  label: LocaleKeys.plannerHomeInProgress.tr(),
                  onTap: onInProgressPressed,
                ),
                endTile: AppLimeTile(
                    number: ltrIsolate('$waitingPartCount'),
                    label: LocaleKeys.plannerHomeWaitingPart.tr(),
                    onTap: onWaitingPartPressed),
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
                  title: LocaleKeys.securityHomeNeedsDecision.tr()),
              AppActionCard(
                chipIcon: AppIcons.circleX,
                chipLabel: LocaleKeys.plannerHomeNotSolved.tr(),
                title: decisionTitle,
                line: decisionLine,
                buttonLabel: LocaleKeys.plannerHomeDecide.tr(),
                onPressed: onDecidePressed,
              ),
              Gap.h12,
              AppSecondaryButton(
                label: LocaleKeys.plannerHomeNewTask.tr(),
                icon: AppIcons.plus,
                onPressed: onNewTaskPressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
