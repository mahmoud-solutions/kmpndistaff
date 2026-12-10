import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/gate_incident_type.dart';
import '../../domain/usecases/report_incident.dart';
import '../backend/gate_backend_context.dart';
import '../widgets/gate_report_issue/gate_report_issue_actions_widget.dart';
import '../widgets/gate_report_issue/gate_report_issue_body.dart';

/// «الإبلاغ عن مشكلة» with a backend: `report_incident` at the guard's
/// post; the report reaches the security supervisor.
class StaffGateReportIssueScreen extends StatefulWidget {
  const StaffGateReportIssueScreen({super.key});

  @override
  State<StaffGateReportIssueScreen> createState() =>
      _StaffGateReportIssueScreenState();
}

class _StaffGateReportIssueScreenState
    extends State<StaffGateReportIssueScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  int _issueIndex = 0;

  /// The design's choices and the server's type for each.
  static const List<GateIncidentType> _types = [
    GateIncidentType.otherProblem,
    GateIncidentType.damage,
    GateIncidentType.suspiciousPerson,
    GateIncidentType.otherProblem,
  ];

  List<AppChoiceData> get _issues => [
        AppChoiceData(
          icon: AppIcons.doorOpen,
          title: LocaleKeys.gateReportOpenDoor.tr(),
          line: LocaleKeys.gateReportOpenDoorLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.lightbulbOff,
          title: LocaleKeys.gateReportLightOut.tr(),
          line: LocaleKeys.gateReportLightOutLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.eye,
          title: LocaleKeys.gateReportSuspicious.tr(),
          line: LocaleKeys.gateReportSuspiciousLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleEllipsis,
          title: LocaleKeys.gateReportOther.tr(),
          line: LocaleKeys.gateReportOtherLine.tr(),
        ),
      ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final issues = _issues;
    final place = GateBackendContext.gateName ?? LocaleKeys.gateGateName.tr();
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.gateReportTitle.tr()),
        body: GateReportIssueBody(
          locationName: place,
          issues: issues,
          onIssueChanged: (index) => _issueIndex = index,
          descriptionController: _descriptionController,
        ),
        pinned: GateReportIssueActionsWidget(
          supervisorName: LocaleKeys.rolesSecurityTitle.tr(),
          onSendPressed: isBusy
              ? null
              : () => send(
                    () => StaffCompound.run(
                      (compoundId) => serviceLocator<ReportIncident>()(
                        ReportIncidentParams(
                          compoundId: compoundId,
                          type: _types[_issueIndex],
                          place: place,
                          // The chosen issue is kept in words: the server
                          // types are broader than the design's choices.
                          description: [
                            issues[_issueIndex].title,
                            _descriptionController.text.trim(),
                          ].where((part) => part.isNotEmpty).join(': '),
                          gateId: GateBackendContext.gateId,
                        ),
                      ),
                    ),
                    onSuccess: (_) {
                      context.showAppMessage(
                          LocaleKeys.gateBackendReportSent.tr());
                      context.pop();
                    },
                  ),
        ),
      ),
    );
  }
}
