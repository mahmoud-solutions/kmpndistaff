import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_fact_data.dart';
import '../../../../../core/widgets/app_fact_list.dart';
import '../../../../../core/widgets/app_home_header.dart';
import '../../../../../core/widgets/app_lime_tile.dart';
import '../../../../../core/widgets/app_lime_tile_pair.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../core/widgets/app_top_sheet.dart';
import '../../../domain/entities/admin_decision_entity.dart';

class AdminOverviewBody extends StatelessWidget {
  const AdminOverviewBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.entriesToday,
    required this.openTasks,
    required this.decisions,
    required this.facts,
    this.onDecisionPressed,
  });

  final String staffName;
  final String roleLine;
  final int entriesToday;
  final int openTasks;
  final List<AdminDecisionEntity> decisions;
  final List<AppFactData> facts;
  final ValueChanged<AdminDecisionEntity>? onDecisionPressed;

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
                    number: '$entriesToday',
                    label: LocaleKeys.adminOverviewEntriesToday.tr()),
                endTile: AppLimeTile(
                    number: '$openTasks',
                    label: LocaleKeys.adminOverviewOpenTasks.tr()),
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
                  title: LocaleKeys.adminOverviewNeedsDecision.tr()),
              AppSpacedColumn(
                children: [
                  for (final decision in decisions)
                    AppListRowCard(
                      icon: decision.icon,
                      title: decision.title,
                      subtitle: decision.line,
                      onTap: onDecisionPressed == null
                          ? null
                          : () => onDecisionPressed!(decision),
                    ),
                ],
              ),
              AppSectionHeader(title: LocaleKeys.adminOverviewToday.tr()),
              AppCard(child: AppFactList(facts: facts)),
            ],
          ),
        ),
      ],
    );
  }
}
