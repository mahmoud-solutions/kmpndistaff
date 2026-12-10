import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../planner_routes.dart';
import '../widgets/planner_decision/planner_decision_body.dart';

class PlannerDecisionScreen extends StatelessWidget {
  const PlannerDecisionScreen({super.key, required this.taskId});

  final String taskId;

  List<AppChoiceData> get _options => [
        AppChoiceData(
          icon: AppIcons.building2,
          title: LocaleKeys.plannerDecisionContractor.tr(),
          line: LocaleKeys.plannerDecisionContractorLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.repeat,
          title: LocaleKeys.plannerDecisionAnotherTech.tr(),
          line: LocaleKeys.plannerSampleAnotherElectrician.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleX,
          title: LocaleKeys.plannerDecisionClose.tr(),
          line: LocaleKeys.plannerDecisionCloseLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.plannerDecisionTitle.tr()),
      body: PlannerDecisionBody(
        title: LocaleKeys.plannerSampleCorridorLight.tr(),
        note: LocaleKeys.plannerSampleTechNote.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.user,
            label: LocaleKeys.plannerDecisionTechnician.tr(),
            value: LocaleKeys.plannerSampleHassanTrade.tr(),
          ),
        ],
        options: _options,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.plannerDecisionHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.plannerDecisionExecute.tr(),
          icon: AppIcons.check,
          onPressed: () => context.go(PlannerRoutes.home),
        ),
      ),
    );
  }
}
