import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/emergency_case_entity.dart';
import '../backend/emergency_backend_texts.dart';
import '../backend/emergency_board.dart';
import '../emergency_routes.dart';
import '../widgets/emergency_cases/emergency_cases_body.dart';

/// «الحالات» with a backend: the open SOS cases and the compound
/// emergency (`emergency_cases(open)`, `active_emergency_info`).
class StaffEmergencyCasesScreen extends StatelessWidget {
  const StaffEmergencyCasesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<EmergencyBoard>(
      load: loadEmergencyBoard,
      hasTabBar: true,
      refreshEvery: const Duration(seconds: 10),
      builder: (context, board, reload) {
        final (cases, emergency, _) = board;
        final declaredAt = emergency?.declaredAt;
        final rows = [
          for (final sos in cases) EmergencyBackendTexts.openCaseRow(sos),
          if (emergency != null)
            EmergencyCaseEntity(
              icon: EmergencyBackendTexts.kindIcon(emergency.kind),
              title: EmergencyBackendTexts.kindTitle(emergency.kind),
              line: LocaleKeys.emergencyCasesDeclaredLine.tr(namedArgs: {
                'done': ltrIsolate('${emergency.acknowledgedGates}'),
                'total': ltrIsolate('${emergency.totalGates}'),
              }),
              time: declaredAt == null ? '' : formatClock(clockOf(declaredAt)),
            ),
        ];
        return AppScaffold(
          hasTabBar: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmergencyCasesBody(
                cases: rows,
                onCasePressed: (index) => index < cases.length
                    ? context.push(EmergencyRoutes.casesSos,
                        extra: cases[index])
                    : context.push(EmergencyRoutes.casesActive),
              ),
              if (rows.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.heartPulse,
                  title: LocaleKeys.emergencyBackendNoOpenCases.tr(),
                  line: LocaleKeys.emergencyBackendNoOpenCasesLine.tr(),
                ),
            ],
          ),
        );
      },
    );
  }
}
