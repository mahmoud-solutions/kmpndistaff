import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_home_header.dart';
import '../../../../../core/widgets/app_lime_tile.dart';
import '../../../../../core/widgets/app_lime_tile_pair.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_top_sheet.dart';
import '../../../domain/entities/finance_decision_entity.dart';
import 'finance_home_decision_tile_widget.dart'; //

class FinanceHomeBody extends StatelessWidget {
  const FinanceHomeBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.collectionRate,
    required this.overdueUnits,
    required this.decisions,
    this.onOverduePressed,
    this.onDecisionPressed,
    this.onIssuePressed,
    this.onNotificationsPressed, //
    this.onCollectionPressed, //
  });

  final String staffName;
  final String roleLine;
  final String collectionRate;
  final int overdueUnits;
  final List<FinanceDecisionEntity> decisions;
  final VoidCallback? onOverduePressed;
  final ValueChanged<FinanceDecisionEntity>? onDecisionPressed;
  final VoidCallback? onIssuePressed;
  final VoidCallback? onNotificationsPressed; //
  final VoidCallback? onCollectionPressed; //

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
                startTile: AppLimeTile( //
                    number: collectionRate, //
                    label: LocaleKeys.financeHomeCollection.tr(), //
                    onTap: onCollectionPressed), //
                endTile: AppLimeTile(
                  number: '$overdueUnits',
                  label: LocaleKeys.financeHomeOverdueUnits.tr(),
                  onTap: onOverduePressed,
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
              AppSectionHeader(title: LocaleKeys.financeHomeTilesTitle.tr()), //
              IntrinsicHeight( //
                child: Row( //
                crossAxisAlignment: CrossAxisAlignment.stretch, //
                children: [ //
                  for (final decision in decisions) ...[ //
                    if (decision != decisions.first) Gap.w8, //
                    Expanded( //
                      child: FinanceHomeDecisionTileWidget( //
                        decision: decision, //
                        onPressed: onDecisionPressed == null //
                            ? null //
                            : () => onDecisionPressed!(decision), //
                      ), //
                    ), //
                  ], //
                ], //
              ), //
              ), //
              Gap.h12,
              AppSecondaryButton(
                label: LocaleKeys.financeHomeIssueInvoices.tr(),
                icon: AppIcons.filePlus,
                onPressed: onIssuePressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
