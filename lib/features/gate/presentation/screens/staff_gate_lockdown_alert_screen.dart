import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/gate_alert_kind.dart';
import '../../domain/entities/gate_fact_entity.dart';
import '../../domain/entities/gate_walkin_entities.dart';
import '../../domain/usecases/acknowledge_emergency.dart';
import '../../domain/usecases/get_active_emergency.dart';
import '../backend/gate_backend_context.dart';
import '../gate_routes.dart';
import '../widgets/gate_alert/gate_alert_actions_widget.dart';
import '../widgets/gate_alert/gate_alert_body.dart';

/// The compound emergency at the gate (`active_emergency_info`). Every
/// scan is refused meanwhile; «تأكيد الاستلام» calls
/// `acknowledge_emergency` for this gate.
class StaffGateLockdownAlertScreen extends StatelessWidget {
  const StaffGateLockdownAlertScreen({super.key});

  /// Emergencies already confirmed on this phone, so the home does not
  /// open the same alert again.
  static final Set<String> acknowledgedIds = {};

  @override
  Widget build(BuildContext context) {
    return AppLoadView<GateEmergencyEntity?>(
      load: () => GateBackendContext.withCompound(
          (compoundId) => serviceLocator<GetActiveEmergency>()(compoundId)),
      surface: AppSurface.dark,
      builder: (context, emergency, reload) {
        final declaredAt = emergency?.declaredAt;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            surface: AppSurface.dark,
            body: GateAlertBody(
              icon: AppIcons.siren,
              title: LocaleKeys.gateAlertLockdownTitle.tr(),
              line: emergency?.place ?? emergency?.kind ?? '',
              facts: [
                if (declaredAt != null)
                  GateFactEntity(
                    icon: AppIcons.clock,
                    label: LocaleKeys.gateAlertStarted.tr(),
                    value: formatClock(clockOf(declaredAt)),
                  ),
                if (emergency?.declaredByName case final name?)
                  GateFactEntity(
                    icon: AppIcons.user,
                    label: LocaleKeys.gateAlertAnnouncedBy.tr(),
                    value: name,
                  ),
                GateFactEntity(
                  icon: AppIcons.ban,
                  label: LocaleKeys.gateAlertInstructions.tr(),
                  value: LocaleKeys.gateSampleLockdownExitOnly.tr(),
                ),
              ],
            ),
            pinned: GateAlertActionsWidget(
              kind: GateAlertKind.lockdown,
              onConfirmPressed: () {
                final emergencyId = emergency?.emergencyId;
                if (emergencyId == null) {
                  context.go(GateRoutes.home);
                  return;
                }
                send(
                  () => GateBackendContext.withGate(
                    (gateId) => serviceLocator<AcknowledgeEmergency>()(
                      AcknowledgeEmergencyParams(
                        emergencyId: emergencyId,
                        gateId: gateId,
                      ),
                    ),
                  ),
                  onSuccess: (_) {
                    acknowledgedIds.add(emergencyId);
                    context.showAppMessage(
                        LocaleKeys.gateBackendEmergencyAcknowledged.tr());
                    context.go(GateRoutes.home);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}
