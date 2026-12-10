import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../gate_routes.dart';
import '../widgets/gate_refuse_reason/gate_refuse_reason_actions_widget.dart';
import '../widgets/gate_refuse_reason/gate_refuse_reason_body.dart';

class GateRefuseReasonScreen extends StatelessWidget {
  const GateRefuseReasonScreen({super.key});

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
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gateRefuseReasonTitle.tr()),
      body: GateRefuseReasonBody(
        personLetter: LocaleKeys.gateSampleAhmedLetter.tr(),
        personName: LocaleKeys.gateSampleAhmedName.tr(),
        personLine: LocaleKeys.gateSampleAhmedLine.tr(),
        reasons: _reasons,
      ),
      pinned: GateRefuseReasonActionsWidget(
        residentName: LocaleKeys.gateSampleOmarName.tr(),
        onLogPressed: () => context.go(GateRoutes.home),
      ),
    );
  }
}
