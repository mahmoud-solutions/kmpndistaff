import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_countdown_chip.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_fact_entity.dart';
import '../gate_routes.dart';
import '../widgets/gate_emergency_access/gate_emergency_access_actions_widget.dart';
import '../widgets/gate_emergency_access/gate_emergency_access_body.dart';

class GateEmergencyAccessScreen extends StatelessWidget {
  const GateEmergencyAccessScreen({super.key});

  List<GateFactEntity> get _facts => [
        GateFactEntity(
          icon: AppIcons.user,
          label: LocaleKeys.gateEmergencyAccessRequester.tr(),
          value: LocaleKeys.gateSampleOmarOwner.tr(),
        ),
        GateFactEntity(
          icon: AppIcons.house,
          label: LocaleKeys.gateWaitingUnit.tr(),
          value: LocaleKeys.gateSampleFlat5bRented.tr(),
        ),
        GateFactEntity(
          icon: AppIcons.droplets,
          label: LocaleKeys.gateEmergencyAccessReason.tr(),
          value: LocaleKeys.gateSampleWaterLeak.tr(),
        ),
        GateFactEntity(
          icon: AppIcons.timer,
          label: LocaleKeys.gateEmergencyAccessDuration.tr(),
          value: LocaleKeys.gateSampleAccessDuration.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(
        title: LocaleKeys.gateEmergencyAccessTitle.tr(),
        trailingAction: AppCountdownChip(
          initialSeconds: 524,
          labelBuilder: (time) => LocaleKeys.gateEmergencyAccessRemaining
              .tr(namedArgs: {'time': time}),
        ),
      ),
      body: GateEmergencyAccessBody(
        heroLine: LocaleKeys.gateEmergencyAccessHeroLine.tr(
          namedArgs: {
            'name': LocaleKeys.gateSampleOmarName.tr(),
            'unit': LocaleKeys.gateSampleFlat5b.tr()
          },
        ),
        facts: _facts,
      ),
      pinned: GateEmergencyAccessActionsWidget(
        tenantName: LocaleKeys.gateSampleKarimName.tr(),
        onApprovePressed: () => context.go(GateRoutes.home),
        onRefusePressed: () => context.go(GateRoutes.home),
      ),
    );
  }
}
