import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_fact_entity.dart';
import '../../domain/entities/gate_scan_result_entity.dart';
import '../../domain/entities/gate_scan_status.dart';
import '../gate_routes.dart';
import '../widgets/gate_scan_result/gate_scan_result_actions_widget.dart';
import '../widgets/gate_scan_result/gate_scan_result_body.dart';

class GateScanResultScreen extends StatelessWidget {
  const GateScanResultScreen({super.key, required this.status});

  final GateScanStatus status;

  GateFactEntity get _gateFact => GateFactEntity(
        icon: AppIcons.mapPin,
        label: LocaleKeys.gateResultGateLabel.tr(),
        value: LocaleKeys.gateSampleMainGate.tr(),
      );

  GateScanResultEntity get _result => switch (status) {
        GateScanStatus.allowed => GateScanResultEntity(
            status: status,
            reason: LocaleKeys.gateSampleOneTimeVisit.tr(),
            personLetter: LocaleKeys.gateSampleAhmedLetter.tr(),
            personName: LocaleKeys.gateSampleAhmedName.tr(),
            personLine: LocaleKeys.gateSampleAhmedLine.tr(),
            residentName: LocaleKeys.gateSampleOmarName.tr(),
            facts: [
              GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateResultAllowedTime.tr(),
                value: formatTimeRange('16:00', '20:00'),
              ),
              _gateFact,
            ],
          ),
        GateScanStatus.refused => GateScanResultEntity(
            status: status,
            reason: LocaleKeys.gateSamplePassExpired.tr(),
            personLetter: LocaleKeys.gateSampleTarekLetter.tr(),
            personName: LocaleKeys.gateSampleTarekName.tr(),
            personLine: LocaleKeys.gateSampleTarekResultLine.tr(),
            residentName: LocaleKeys.gateSampleSaraName.tr(),
            facts: [
              GateFactEntity(
                icon: AppIcons.calendarX,
                label: LocaleKeys.gateResultPassEnded.tr(),
                value: LocaleKeys.gateResultYesterdayAt
                    .tr(namedArgs: {'time': formatClock('20:00')}),
              ),
              _gateFact,
            ],
          ),
        GateScanStatus.worker => GateScanResultEntity(
            status: status,
            reason: LocaleKeys.gateSampleWorkerReason.tr(),
            personLetter: LocaleKeys.gateSampleRaniaLetter.tr(),
            personName: LocaleKeys.gateSampleRaniaName.tr(),
            personLine: LocaleKeys.gateSampleRaniaResultLine.tr(),
            residentName: LocaleKeys.gateSampleOmarName.tr(),
            facts: [
              GateFactEntity(
                icon: AppIcons.calendarDays,
                label: LocaleKeys.gateResultWorkDays.tr(),
                value: LocaleKeys.gateSampleWorkDaysValue.tr(),
              ),
              GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateResultWorkHours.tr(),
                value: formatTimeRange('9:00', '17:00'),
              ),
              GateFactEntity(
                icon: AppIcons.calendarCheck,
                label: LocaleKeys.gateResultValidUntil.tr(),
                value: LocaleKeys.gateSampleValidUntilValue.tr(),
              ),
            ],
          ),
        GateScanStatus.resident => GateScanResultEntity(
            status: status,
            reason: LocaleKeys.gateSampleResidentVilla27.tr(),
            personLetter: LocaleKeys.gateSampleOmarLetter.tr(),
            personName: LocaleKeys.gateSampleOmarName.tr(),
            personLine: LocaleKeys.gateSampleOmarUnitLine.tr(),
            facts: [
              GateFactEntity(
                icon: AppIcons.car,
                label: LocaleKeys.gateResultUnitCarsInside.tr(),
                value: LocaleKeys.gateResultCarsCount.tr(namedArgs: {
                  'inside': ltrIsolate('2'),
                  'total': ltrIsolate('3')
                }),
              ),
              GateFactEntity(
                icon: AppIcons.squareParking,
                label: LocaleKeys.gateResultParkingSpot.tr(),
                value: LocaleKeys.gateSampleParkingValue.tr(),
              ),
            ],
          ),
        GateScanStatus.lockdown => GateScanResultEntity(
            status: status,
            reason: LocaleKeys.gateSampleLockdownExitOnly.tr(),
            facts: [
              GateFactEntity(
                icon: AppIcons.flame,
                label: LocaleKeys.gateResultLockdownReason.tr(),
                value: LocaleKeys.gateSampleLockdownReasonValue.tr(),
              ),
              GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateResultLockdownStarted.tr(),
                value: formatClock('16:42'),
              ),
              GateFactEntity(
                icon: AppIcons.user,
                label: LocaleKeys.gateResultLockdownBy.tr(),
                value: LocaleKeys.rolesEmergencyStaff.tr(),
              ),
            ],
          ),
      };

  String _explanation(GateScanResultEntity result) => switch (status) {
        GateScanStatus.allowed => LocaleKeys.gateResultAllowedHint
            .tr(namedArgs: {'name': result.residentName ?? ''}),
        GateScanStatus.refused => LocaleKeys.gateSampleSaraRenewHint.tr(),
        GateScanStatus.worker => LocaleKeys.gateSampleWorkerHint.tr(),
        GateScanStatus.resident => LocaleKeys.gateResultResidentHint.tr(),
        GateScanStatus.lockdown => LocaleKeys.gateResultLockdownHint.tr(),
      };

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final returnsToScanner =
        status == GateScanStatus.resident || status == GateScanStatus.lockdown;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gateResultTitle.tr()),
      body: GateScanResultBody(result: result),
      pinned: GateScanResultActionsWidget(
        status: status,
        explanation: _explanation(result),
        residentName: result.residentName,
        onPrimaryPressed: returnsToScanner
            ? () => context.pop()
            : () => context.go(GateRoutes.home),
        onSecondaryPressed: status.isAllowed
            ? () => context.push(GateRoutes.refuseReason)
            : () {},
      ),
    );
  }
}
