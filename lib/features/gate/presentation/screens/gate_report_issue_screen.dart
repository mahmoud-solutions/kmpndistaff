import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/gate_report_issue/gate_report_issue_actions_widget.dart';
import '../widgets/gate_report_issue/gate_report_issue_body.dart';

class GateReportIssueScreen extends StatelessWidget {
  const GateReportIssueScreen({super.key});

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
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gateReportTitle.tr()),
      body: GateReportIssueBody(
          locationName: LocaleKeys.gateSampleStairs5.tr(), issues: _issues),
      pinned: GateReportIssueActionsWidget(
        supervisorName: LocaleKeys.rolesSecurityStaff.tr(),
        onSendPressed: () => context.pop(),
      ),
    );
  }
}
