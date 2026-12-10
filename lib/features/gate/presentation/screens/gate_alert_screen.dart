import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/gate_alert_kind.dart';
import '../../domain/entities/gate_fact_entity.dart';
import '../gate_routes.dart';
import '../widgets/gate_alert/gate_alert_actions_widget.dart';
import '../widgets/gate_alert/gate_alert_body.dart';

class GateAlertScreen extends StatelessWidget {
  const GateAlertScreen({super.key, required this.kind});

  final GateAlertKind kind;

  List<GateFactEntity> get _facts {
    final officer = LocaleKeys.rolesEmergencyStaff.tr();
    return switch (kind) {
      GateAlertKind.ambulance => [
          GateFactEntity(
            icon: AppIcons.heartPulse,
            label: LocaleKeys.gateAlertCase.tr(),
            value: LocaleKeys.gateSampleMedicalVilla27.tr(),
          ),
          GateFactEntity(
            icon: AppIcons.user,
            label: LocaleKeys.gateAlertEmergencyOfficer.tr(),
            value: LocaleKeys.gateAlertOfficerOnTheWay
                .tr(namedArgs: {'name': officer}),
          ),
          GateFactEntity(
            icon: AppIcons.clock,
            label: LocaleKeys.gateAlertEta.tr(),
            value: LocaleKeys.gateAlertWithinMinutes
                .tr(namedArgs: {'count': ltrIsolate('6')}),
          ),
        ],
      GateAlertKind.lockdown => [
          GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateAlertStarted.tr(),
              value: formatClock('16:42')),
          GateFactEntity(
              icon: AppIcons.user,
              label: LocaleKeys.gateAlertAnnouncedBy.tr(),
              value: officer),
          GateFactEntity(
            icon: AppIcons.ban,
            label: LocaleKeys.gateAlertInstructions.tr(),
            value: LocaleKeys.gateSampleLockdownExitOnly.tr(),
          ),
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      body: GateAlertBody(
        icon: kind == GateAlertKind.ambulance
            ? AppIcons.ambulance
            : AppIcons.siren,
        title: kind == GateAlertKind.ambulance
            ? LocaleKeys.gateAlertAmbulanceTitle.tr()
            : LocaleKeys.gateAlertLockdownTitle.tr(),
        line: kind == GateAlertKind.ambulance
            ? LocaleKeys.gateAlertAmbulanceLine
                .tr(namedArgs: {'gate': LocaleKeys.gateGateName.tr()})
            : LocaleKeys.gateSampleLockdownReasonValue.tr(),
        facts: _facts,
      ),
      pinned: GateAlertActionsWidget(
          kind: kind, onConfirmPressed: () => context.go(GateRoutes.home)),
    );
  }
}
