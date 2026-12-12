import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/call_contact.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/sos_case_entity.dart';
import '../../domain/usecases/end_emergency.dart';
import '../../domain/usecases/get_compound_emergency.dart';
import '../backend/emergency_backend_texts.dart';
import '../emergency_routes.dart';
import '../widgets/emergency_active/emergency_active_body.dart';

/// The running compound emergency with a backend: which gates confirmed
/// (`emergency_status`), and «إنهاء حالة الطوارئ» (`end_emergency`).
class StaffEmergencyActiveScreen extends StatelessWidget {
  const StaffEmergencyActiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<CompoundEmergencyEntity?>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetCompoundEmergency>()(compoundId)),
      surface: AppSurface.dark,
      refreshEvery: const Duration(seconds: 10),
      builder: (context, emergency, reload) {
        if (emergency == null) {
          return AppScaffold(
            surface: AppSurface.dark,
            body: AppStatusBody.message(
              icon: AppIcons.shieldCheck,
              title: LocaleKeys.emergencyBackendNoOpenCases.tr(),
              line: LocaleKeys.emergencyBackendNoOpenCasesLine.tr(),
            ),
          );
        }
        final declaredAt = emergency.declaredAt;
        final minutes = declaredAt == null
            ? 0
            : DateTime.now().difference(declaredAt).inMinutes;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            surface: AppSurface.dark,
            body: EmergencyActiveBody(
              timeLabel: LocaleKeys.emergencyActiveStartedAgo
                  .tr(namedArgs: {'count': ltrIsolate('$minutes')}),
              title: [
                EmergencyBackendTexts.kindTitle(emergency.kind),
                if (emergency.place case final place?) place,
              ].join('، '),
              facts: [
                AppInfoLineData(
                  icon: AppIcons.doorOpen,
                  label: LocaleKeys.emergencyActiveGates.tr(),
                  value: LocaleKeys.emergencyActiveGatesReceived.tr(namedArgs: {
                    'done': ltrIsolate('${emergency.acknowledgedGates}'),
                    'total': ltrIsolate('${emergency.totalGates}'),
                  }),
                ),
                if (declaredAt != null)
                  AppInfoLineData(
                    icon: AppIcons.clock,
                    label: LocaleKeys.emergencyActiveStarted.tr(),
                    value: formatClock(clockOf(declaredAt)),
                  ),
              ],
              pendingGateName: emergency.missingGateNames.isEmpty
                  ? ''
                  : emergency.missingGateNames.join('، '),
              pendingOfficerName: emergency.missingOfficerName ?? '',
              onPendingCallPressed: () =>
                  callContact(context, emergency.missingOfficerPhone),
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.emergencyActiveHint.tr(),
              primary: AppPrimaryButton(
                label: LocaleKeys.emergencyActiveEnd.tr(),
                icon: AppIcons.shieldCheck,
                isLoading: isBusy,
                onPressed: () {
                  final emergencyId = emergency.emergencyId;
                  if (emergencyId == null) return;
                  send(
                    () => serviceLocator<EndEmergency>()(emergencyId),
                    onSuccess: (_) {
                      context.showAppMessage(
                          LocaleKeys.emergencyBackendEmergencyEnded.tr());
                      context.go(EmergencyRoutes.home);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
