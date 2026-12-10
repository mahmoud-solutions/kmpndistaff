import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/gate_fact_entity.dart';
import '../../domain/entities/gate_scan_outcome_entity.dart';
import '../../domain/entities/gate_scan_result_entity.dart';
import '../../domain/entities/gate_scan_status.dart';
import '../../domain/usecases/admit_scanned_entry.dart';
import '../../domain/usecases/refuse_scanned_entry.dart';
import '../backend/gate_backend_context.dart';
import '../backend/gate_backend_texts.dart';
import '../backend/gate_scan_status_of.dart';
import '../gate_routes.dart';
import '../widgets/gate_scan_result/gate_scan_result_actions_widget.dart';
import '../widgets/gate_scan_result/gate_scan_result_body.dart';

/// The answer of a scan with a backend: «السماح بالدخول» calls
/// `admit_entry`, «تسجيل الرفض» calls `refuse_entry` with the scan's own
/// reason, «رفض الدخول» opens the reason screen.
class StaffGateScanResultScreen extends StatelessWidget {
  const StaffGateScanResultScreen({super.key, required this.outcome});

  final GateScanOutcomeEntity outcome;

  GateScanStatus get _status => gateScanStatusOf(outcome);

  GateFactEntity? get _gateFact {
    final gateName = GateBackendContext.gateName;
    if (gateName == null) return null;
    return GateFactEntity(
      icon: AppIcons.mapPin,
      label: LocaleKeys.gateResultGateLabel.tr(),
      value: gateName,
    );
  }

  GateScanResultEntity _resultFor(String languageCode) {
    final status = _status;
    final name = outcome.personName;
    final hasWindow =
        outcome.windowStartsAt != null && outcome.windowEndsAt != null;
    final gateFact = _gateFact;
    final facts = switch (status) {
      GateScanStatus.allowed => [
          if (hasWindow)
            GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateResultAllowedTime.tr(),
              value: GateBackendTexts.window(
                  outcome.windowStartsAt, outcome.windowEndsAt),
            ),
          if (gateFact != null) gateFact,
        ],
      GateScanStatus.refused => [
          if (outcome.windowEndsAt case final endedAt?)
            GateFactEntity(
              icon: AppIcons.calendarX,
              label: LocaleKeys.gateResultPassEnded.tr(),
              value: formatClock(clockOf(endedAt)),
            ),
          if (gateFact != null) gateFact,
        ],
      GateScanStatus.worker => [
          if (outcome.workDays case final days?)
            GateFactEntity(
              icon: AppIcons.calendarDays,
              label: LocaleKeys.gateResultWorkDays.tr(),
              value: days,
            ),
          if (hasWindow)
            GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateResultWorkHours.tr(),
              value: GateBackendTexts.window(
                  outcome.windowStartsAt, outcome.windowEndsAt),
            ),
          if (outcome.validUntil case final until?)
            GateFactEntity(
              icon: AppIcons.calendarCheck,
              label: LocaleKeys.gateResultValidUntil.tr(),
              value: dayAndDateOf(until, languageCode),
            ),
        ],
      GateScanStatus.resident => [
          if (outcome.parkingBay case final bay?)
            GateFactEntity(
              icon: AppIcons.squareParking,
              label: LocaleKeys.gateResultParkingSpot.tr(),
              value: bay,
            ),
        ],
      GateScanStatus.lockdown => [
          if (outcome.emergencyDeclaredAt case final at?)
            GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateResultLockdownStarted.tr(),
              value: formatClock(clockOf(at)),
            ),
          if (outcome.emergencyDeclaredBy case final by?)
            GateFactEntity(
              icon: AppIcons.user,
              label: LocaleKeys.gateResultLockdownBy.tr(),
              value: by,
            ),
        ],
    };
    return GateScanResultEntity(
      status: status,
      reason: switch (status) {
        GateScanStatus.refused ||
        GateScanStatus.lockdown =>
          GateBackendTexts.reason(outcome.reasonCode),
        _ => GateBackendTexts.kindAndUnit(outcome.passKind, outcome.unitName),
      },
      personLetter: name == null ? null : firstLetter(name),
      personName: name,
      personLine:
          GateBackendTexts.kindAndUnit(outcome.passKind, outcome.unitName),
      residentName: outcome.hostName,
      facts: facts,
    );
  }

  String _explanation(GateScanResultEntity result) => switch (_status) {
        GateScanStatus.allowed => LocaleKeys.gateResultAllowedHint
            .tr(namedArgs: {'name': result.residentName ?? ''}),
        GateScanStatus.refused => GateBackendTexts.reason(outcome.reasonCode),
        GateScanStatus.worker => LocaleKeys.gateSampleWorkerHint.tr(),
        GateScanStatus.resident => LocaleKeys.gateResultResidentHint.tr(),
        GateScanStatus.lockdown => LocaleKeys.gateResultLockdownHint.tr(),
      };

  @override
  Widget build(BuildContext context) {
    final result = _resultFor(context.locale.languageCode);
    final status = _status;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.gateResultTitle.tr()),
        body: GateScanResultBody(result: result),
        pinned: GateScanResultActionsWidget(
          status: status,
          explanation: _explanation(result),
          residentName: result.residentName,
          onPrimaryPressed: switch (status) {
            GateScanStatus.allowed || GateScanStatus.worker => () => send(
                  () => serviceLocator<AdmitScannedEntry>()(outcome.scanId),
                  onSuccess: (_) {
                    context.showAppMessage(LocaleKeys.gateBackendAdmitted.tr());
                    context.go(GateRoutes.home);
                  },
                ),
            GateScanStatus.refused => () => send(
                  () => serviceLocator<RefuseScannedEntry>()(
                    RefuseScannedEntryParams(
                      scanId: outcome.scanId,
                      reasonCode: outcome.reasonCode ?? 'other',
                    ),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.gateBackendRefusalLogged.tr());
                    context.go(GateRoutes.home);
                  },
                ),
            GateScanStatus.resident || GateScanStatus.lockdown => () =>
                context.pop(),
          },
          onSecondaryPressed: status.isAllowed
              ? () => context.push(GateRoutes.refuseReason, extra: outcome)
              : () {},
        ),
      ),
    );
  }
}
