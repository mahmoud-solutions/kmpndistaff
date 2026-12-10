import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/residents_rule_entity.dart';
import '../residents_routes.dart';
import '../widgets/residents_rules/residents_rules_body.dart';

class ResidentsRulesScreen extends StatelessWidget {
  const ResidentsRulesScreen({super.key});

  List<ResidentsRuleEntity> get _rules => [
        ResidentsRuleEntity(
          id: 'visitors',
          icon: AppIcons.users,
          title: LocaleKeys.residentsRulesVisitors.tr(),
          line: LocaleKeys.residentsRulesVisitorsLine
              .tr(namedArgs: {'from': formatClock('08:00')}),
        ),
        ResidentsRuleEntity(
          id: 'workers',
          icon: AppIcons.hardHat,
          title: LocaleKeys.residentsRulesWorkers.tr(),
          line: formatTimeRange('07:00', '19:00'),
        ),
        ResidentsRuleEntity(
          id: 'delivery',
          icon: AppIcons.package,
          title: LocaleKeys.residentsRulesDelivery.tr(),
          line: LocaleKeys.residentsRulesAllDay.tr(),
        ),
        ResidentsRuleEntity(
          id: 'blocked-days',
          icon: AppIcons.calendarX,
          title: LocaleKeys.residentsRulesBlockedDays.tr(),
          line: LocaleKeys.residentsRegistrationNone.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsMoreVisitorRules.tr()),
      body: ResidentsRulesBody(
        rules: _rules,
        onRulePressed: (rule) {
          if (rule.id == 'visitors') {
            context.push(ResidentsRoutes.editRule(rule.id));
          }
        },
      ),
    );
  }
}
