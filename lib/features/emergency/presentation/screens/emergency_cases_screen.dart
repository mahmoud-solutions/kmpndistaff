import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/emergency_case_entity.dart';
import '../emergency_routes.dart';
import '../widgets/emergency_cases/emergency_cases_body.dart';

class EmergencyCasesScreen extends StatelessWidget {
  const EmergencyCasesScreen({super.key});

  List<EmergencyCaseEntity> get _cases => [
        EmergencyCaseEntity(
          icon: AppIcons.heartPulse,
          title: LocaleKeys.emergencySosTitle
              .tr(namedArgs: {'unit': LocaleKeys.emergencySampleVilla27.tr()}),
          line: LocaleKeys.emergencyCasesOnSiteLine
              .tr(namedArgs: {'name': LocaleKeys.emergencySampleOmarName.tr()}),
          time: formatClock('16:41'),
        ),
        EmergencyCaseEntity(
          icon: AppIcons.flame,
          title: LocaleKeys.emergencySampleFireTitle.tr(),
          line: LocaleKeys.emergencyCasesDeclaredLine.tr(
              namedArgs: {'done': ltrIsolate('2'), 'total': ltrIsolate('3')}),
          time: formatClock('16:42'),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: EmergencyCasesBody(
        cases: _cases,
        onCasePressed: (index) => context.push(index == 0
            ? EmergencyRoutes.casesSos
            : EmergencyRoutes.casesActive),
      ),
    );
  }
}
