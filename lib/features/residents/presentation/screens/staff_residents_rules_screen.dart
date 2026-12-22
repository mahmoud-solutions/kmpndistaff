import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/residents_backend_entities.dart';
import '../../domain/entities/residents_rule_entity.dart';
import '../../domain/usecases/get_visitor_rules.dart';
import '../../helpers/residents_helpers.dart'; //
import '../residents_routes.dart';
import '../widgets/residents_rules/residents_rules_body.dart';

/// «قواعد الزوار» with a backend (`visitor_rules_summary`). A rule opens
/// [StaffResidentsEditRuleScreen], which saves it with `save_visitor_rules`.
class StaffResidentsRulesScreen extends StatelessWidget {
  const StaffResidentsRulesScreen({super.key});

  static String _line(VisitorRuleEntity rule) {
    final parts = <String>[
      if (rule.allowedFrom != null && rule.allowedUntil != null)
        LocaleKeys.residentsBackendRuleHours.tr(namedArgs: {
          'from': formatClock(_hhmm(rule.allowedFrom!)),
          'until': formatClock(_hhmm(rule.allowedUntil!)),
        }),
      if (rule.maxWindowHours case final hours?)
        LocaleKeys.residentsBackendRuleMaxHours
            .tr(namedArgs: {'count': '$hours'}),
      if (rule.blockedWeekdays.isNotEmpty)
        LocaleKeys.residentsBackendRuleBlockedDays
            .tr(namedArgs: {'count': '${rule.blockedWeekdays.length}'}),
    ];
    return parts.isEmpty
        ? LocaleKeys.residentsBackendRuleNoLimit.tr()
        : parts.join(' · ');
  }

  /// `07:00:00` → `07:00`.
  static String _hhmm(String time) =>
      time.length >= 5 ? time.substring(0, 5) : time;

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsMoreVisitorRules.tr());
    return AppLoadView<List<VisitorRuleEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetVisitorRules>()(compoundId)),
      backRow: backRow,
      builder: (context, rows, reload) { //
        final rules = getAllVisitorRules(rows); //
        return AppScaffold( //
          backRow: backRow,
          body: ResidentsRulesBody(
            rules: [
              for (final rule in rules)
                ResidentsRuleEntity(
                  id: rule.kind,
                  icon: getVisitorRuleIcon(rule.kind), //
                  title: getVisitorRuleKindText(rule.kind), //
                  line: _line(rule),
                ),
            ],
            onRulePressed: (entity) async { //
              await context.push( //
                ResidentsRoutes.editRule(entity.id), //
                extra: rules.firstWhere((row) => row.kind == entity.id), //
              ); //
              reload(); //
            }, //
          ),
        ); //
      }, //
    );
  }
}
