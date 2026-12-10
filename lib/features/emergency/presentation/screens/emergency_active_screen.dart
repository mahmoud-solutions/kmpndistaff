import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../emergency_routes.dart';
import '../widgets/emergency_active/emergency_active_body.dart';

class EmergencyActiveScreen extends StatelessWidget {
  const EmergencyActiveScreen({super.key});

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
          icon: AppIcons.doorOpen,
          label: LocaleKeys.emergencyActiveGates.tr(),
          value: LocaleKeys.emergencyActiveGatesReceived.tr(
              namedArgs: {'done': ltrIsolate('2'), 'total': ltrIsolate('3')}),
        ),
        AppInfoLineData(
          icon: AppIcons.ban,
          label: LocaleKeys.emergencyActivePasses.tr(),
          value: LocaleKeys.emergencyActivePassesStopped.tr(),
        ),
        AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.emergencyActiveStarted.tr(),
            value: formatClock('16:42')),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      body: EmergencyActiveBody(
        timeLabel: LocaleKeys.emergencyActiveStartedAgo
            .tr(namedArgs: {'count': ltrIsolate('6')}),
        title: LocaleKeys.emergencySampleFireTitle.tr(),
        facts: _facts,
        pendingGateName: LocaleKeys.emergencySampleServiceGate.tr(),
        pendingOfficerName: LocaleKeys.emergencySampleEmadName.tr(),
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.emergencyActiveHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.emergencyActiveEnd.tr(),
          icon: AppIcons.shieldCheck,
          onPressed: () => context.go(EmergencyRoutes.home),
        ),
      ),
    );
  }
}
