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
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_top_sheet.dart';
import 'desk_home_actions_widget.dart';

class DeskHomeBody extends StatelessWidget {
  const DeskHomeBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.waitingParcelsCount,
    required this.storedItemsCount,
    this.stuckSince,
    this.stuckTitle,
    this.stuckLine,
    this.onWaitingParcelsPressed,
    this.onStoredItemsPressed,
    this.onViewParcelPressed,
    this.onReceiveParcelPressed,
    this.onFoundSomethingPressed,
  });

  final String staffName;
  final String roleLine;
  final int waitingParcelsCount;
  final int storedItemsCount;

  /// The parcel stuck at the desk; the card is hidden when [stuckTitle] is
  /// null.
  final String? stuckSince;
  final String? stuckTitle;
  final String? stuckLine;
  final VoidCallback? onWaitingParcelsPressed;
  final VoidCallback? onStoredItemsPressed;
  final VoidCallback? onViewParcelPressed;
  final VoidCallback? onReceiveParcelPressed;
  final VoidCallback? onFoundSomethingPressed;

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
                  number: '$waitingParcelsCount',
                  label: LocaleKeys.deskHomeWaitingParcels.tr(),
                  onTap: onWaitingParcelsPressed,
                ),
                endTile: AppLimeTile(
                  number: '$storedItemsCount',
                  label: LocaleKeys.deskHomeStoredItems.tr(),
                  onTap: onStoredItemsPressed,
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
              if (stuckTitle case final title?) ...[
                AppSectionHeader(title: LocaleKeys.deskHomeNeedsDecision.tr()),
                AppActionCard(
                  chipIcon: AppIcons.clockAlert,
                  chipLabel: stuckSince ?? '',
                  title: title,
                  line: stuckLine ?? '',
                  buttonLabel: LocaleKeys.deskHomeViewParcel.tr(),
                  onPressed: onViewParcelPressed,
                ),
                Gap.h12,
              ],
              DeskHomeActionsWidget(
                onReceiveParcelPressed: onReceiveParcelPressed,
                onFoundSomethingPressed: onFoundSomethingPressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
