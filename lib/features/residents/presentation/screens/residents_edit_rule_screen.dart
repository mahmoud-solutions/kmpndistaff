import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/residents_edit_rule/residents_edit_rule_body.dart';

class ResidentsEditRuleScreen extends StatelessWidget {
  const ResidentsEditRuleScreen({super.key, required this.ruleId});

  final String ruleId;

  List<String> get _durations => [
        LocaleKeys.residentsRulesHours4.tr(),
        LocaleKeys.residentsRulesHours8.tr(),
        LocaleKeys.residentsRulesHours12.tr(),
        LocaleKeys.residentsRulesFullDay.tr(),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsRulesEditTitle.tr()),
      body: ResidentsEditRuleBody(
        fromTime: '08:00',
        toTime: '00:00',
        durations: _durations,
        initialDurationIndex: 2,
        impactLine: LocaleKeys.residentsRulesImpactLine.tr(
          namedArgs: {'new': formatClock('00:00'), 'old': formatClock('02:00')},
        ),
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsRulesSave.tr(),
          icon: AppIcons.check,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
