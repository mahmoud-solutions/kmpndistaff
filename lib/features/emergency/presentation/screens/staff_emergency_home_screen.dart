import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../gate/presentation/backend/gate_backend_texts.dart';
import '../backend/emergency_backend_texts.dart';
import '../backend/emergency_board.dart';
import '../emergency_routes.dart';
import '../widgets/emergency_home/emergency_home_body.dart';
import '../../../auth/presentation/staff_compound.dart';

/// The emergency officer's home with a backend: the open SOS cases (the
/// first one as the «يحتاج قرارك» card) and the declare button.
class StaffEmergencyHomeScreen extends StatelessWidget {
  const StaffEmergencyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<EmergencyBoard>(
      load: loadEmergencyBoard,
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(seconds: 10),
      builder: (context, board, reload) {
        final (cases, emergency, yesterdayCount) = board;
        final firstCase = cases.isEmpty ? null : cases.first;
        return AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: EmergencyHomeBody(
            staffName: StaffCompound.nameOr(
              LocaleKeys.rolesEmergencyTitle.tr(),
              languageCode: context.locale.languageCode,
            ),
            roleName: LocaleKeys.rolesEmergencyTitle.tr(),
            postName: LocaleKeys.rolesEmergencyPost.tr(),
            openCasesCount: cases.length + (emergency == null ? 0 : 1),
            yesterdayCasesCount: yesterdayCount,
            hasOpenCase: firstCase != null,
            caseTitle: firstCase == null
                ? ''
                : EmergencyBackendTexts.sosTitle(firstCase),
            caseLine: firstCase == null
                ? ''
                : EmergencyBackendTexts.raisedBy(firstCase),
            caseSince: GateBackendTexts.timeAgo(firstCase?.raisedAt),
            onOpenCasesPressed: () => context.go(EmergencyRoutes.cases),
            onCasePressed: firstCase == null
                ? null
                : () => context.push(EmergencyRoutes.sos, extra: firstCase),
            onDeclarePressed: () => context.push(emergency == null
                ? EmergencyRoutes.declare
                : EmergencyRoutes.active),
          ),
        );
      },
    );
  }
}
