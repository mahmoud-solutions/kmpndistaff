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
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../gate/presentation/backend/gate_backend_texts.dart';
import '../../domain/entities/emergency_contact_entity.dart';
import '../../domain/entities/sos_case_entity.dart';
import '../../domain/usecases/end_sos_case.dart';
import '../../domain/usecases/request_sos_gate_open.dart';
import '../../domain/usecases/set_sos_arrived.dart';
import '../../domain/usecases/set_sos_on_the_way.dart';
import '../backend/emergency_backend_texts.dart';
import '../emergency_routes.dart';
import '../widgets/emergency_backend/emergency_end_sos_sheet_widget.dart';
import '../widgets/emergency_sos/emergency_sos_body.dart';

/// A medical SOS with a backend. The main button follows the case:
/// «أنا في الطريق» (`sos_on_the_way`), «وصلت» (`sos_arrived`), then
/// «إنهاء الحالة» (`end_sos` with the outcome). The other button asks the
/// gate to open for the ambulance (`sos_request_gate_open`).
class StaffEmergencySosScreen extends StatelessWidget {
  const StaffEmergencySosScreen({super.key, required this.sos});

  final SosCaseEntity sos;

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) {
        void done(String message) {
          context.showAppMessage(message);
          context.go(EmergencyRoutes.home);
        }

        return AppScaffold(
          surface: AppSurface.dark,
          body: EmergencySosBody(
            timeLabel: GateBackendTexts.timeAgo(sos.raisedAt),
            title: EmergencyBackendTexts.sosTitle(sos),
            line: EmergencyBackendTexts.raisedBy(sos),
            facts: [
              if (sos.nearestGateName case final gate?)
                AppInfoLineData(
                  icon: AppIcons.doorOpen,
                  label: LocaleKeys.emergencySosNearestGate.tr(),
                  value: gate,
                ),
            ],
            contacts: [
              if (sos.raisedByPhone case final phone?)
                EmergencyContactEntity(
                  icon: AppIcons.phone,
                  title: LocaleKeys.emergencySosResidentPhone.tr(),
                  number: formatPhone(phone),
                ),
              EmergencyContactEntity(
                icon: AppIcons.ambulance,
                title: LocaleKeys.emergencySosAmbulance.tr(),
                number: ltrIsolate('123'),
              ),
            ],
            onContactPressed: (contact) =>
                callContact(context, contact.number),
          ),
          pinned: AppPinnedActions(
            secondary: AppSecondaryButton(
              label: LocaleKeys.emergencySosOpenGate.tr(),
              icon: AppIcons.doorOpen,
              onPressed: () => send(
                () => serviceLocator<RequestSosGateOpen>()(sos.id),
                onSuccess: (_) => context.showAppMessage(
                    LocaleKeys.emergencyBackendGateOpenRequested.tr()),
              ),
            ),
            primary: switch (sos.status) {
              SosCaseStatus.raised => AppPrimaryButton(
                  label: LocaleKeys.emergencySosOnMyWay.tr(),
                  icon: AppIcons.navigation,
                  isLoading: isBusy,
                  onPressed: () => send(
                    () => serviceLocator<SetSosOnTheWay>()(
                      SetSosOnTheWayParams(
                          caseId: sos.id, version: sos.version),
                    ),
                    onSuccess: (_) =>
                        done(LocaleKeys.emergencyBackendOnTheWayDone.tr()),
                  ),
                ),
              SosCaseStatus.onTheWay => AppPrimaryButton(
                  label: LocaleKeys.emergencyBackendArrived.tr(),
                  icon: AppIcons.mapPin,
                  isLoading: isBusy,
                  onPressed: () => send(
                    () => serviceLocator<SetSosArrived>()(
                      SetSosArrivedParams(caseId: sos.id, version: sos.version),
                    ),
                    onSuccess: (_) =>
                        done(LocaleKeys.emergencyBackendArrivedDone.tr()),
                  ),
                ),
              SosCaseStatus.arrived || SosCaseStatus.ended => AppPrimaryButton(
                  label: LocaleKeys.emergencyBackendEndCase.tr(),
                  icon: AppIcons.check,
                  isLoading: isBusy,
                  onPressed: sos.status == SosCaseStatus.ended
                      ? null
                      : () => showAppFloatingSheet<void>(
                            context,
                            builder: (sheetContext) =>
                                EmergencyEndSosSheetWidget(
                              onConfirmed: (outcome, note) {
                                Navigator.pop(sheetContext);
                                send(
                                  () => serviceLocator<EndSosCase>()(
                                    EndSosCaseParams(
                                      caseId: sos.id,
                                      outcome: outcome,
                                      note: note,
                                      version: sos.version,
                                    ),
                                  ),
                                  onSuccess: (_) => done(LocaleKeys
                                      .emergencyBackendCaseClosed
                                      .tr()),
                                );
                              },
                            ),
                          ),
                ),
            },
          ),
        );
      },
    );
  }
}
