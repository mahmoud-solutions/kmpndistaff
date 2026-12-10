import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_scan_outcome_entity.dart';
import '../../domain/usecases/refuse_scanned_entry.dart';
import '../backend/gate_backend_texts.dart';
import '../gate_routes.dart';
import '../widgets/gate_refuse_reason/gate_refuse_reason_actions_widget.dart';
import '../widgets/gate_refuse_reason/gate_refuse_reason_body.dart';

/// «لماذا ترفض الدخول؟» with a backend: `refuse_entry` with id_mismatch,
/// resident_asked_block or other, and the optional note.
class StaffGateRefuseReasonScreen extends StatefulWidget {
  const StaffGateRefuseReasonScreen({super.key, required this.outcome});

  final GateScanOutcomeEntity outcome;

  @override
  State<StaffGateRefuseReasonScreen> createState() =>
      _StaffGateRefuseReasonScreenState();
}

class _StaffGateRefuseReasonScreenState
    extends State<StaffGateRefuseReasonScreen> {
  static const List<String> _reasonCodes = [
    'id_mismatch',
    'resident_asked_block',
    'other',
  ];

  final TextEditingController _noteController = TextEditingController();
  int _reasonIndex = 0;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.idCard,
          title: LocaleKeys.gateRefuseReasonIdMismatch.tr(),
          line: LocaleKeys.gateRefuseReasonIdMismatchLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.userX,
          title: LocaleKeys.gateRefuseReasonResidentBlocked.tr(),
          line: LocaleKeys.gateRefuseReasonResidentBlockedLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleEllipsis,
          title: LocaleKeys.gateRefuseReasonOther.tr(),
          line: LocaleKeys.gateRefuseReasonOtherLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final outcome = widget.outcome;
    final name = outcome.personName ?? '';
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.gateRefuseReasonTitle.tr()),
        body: GateRefuseReasonBody(
          personLetter: firstLetter(name),
          personName: name,
          personLine:
              GateBackendTexts.kindAndUnit(outcome.passKind, outcome.unitName),
          reasons: _reasons,
          onReasonChanged: (index) => _reasonIndex = index,
          noteController: _noteController,
        ),
        pinned: GateRefuseReasonActionsWidget(
          residentName: outcome.hostName ?? '',
          onLogPressed: () => send(
            () => serviceLocator<RefuseScannedEntry>()(
              RefuseScannedEntryParams(
                scanId: outcome.scanId,
                reasonCode: _reasonCodes[_reasonIndex],
                note: _noteController.text,
              ),
            ),
            onSuccess: (_) {
              context.showAppMessage(LocaleKeys.gateBackendRefusalLogged.tr());
              context.go(GateRoutes.home);
            },
          ),
        ),
      ),
    );
  }
}
