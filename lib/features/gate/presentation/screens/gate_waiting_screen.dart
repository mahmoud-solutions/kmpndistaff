import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_resident_answer.dart';
import '../../domain/entities/gate_visit_request_entity.dart';
import '../gate_routes.dart';
import '../widgets/gate_waiting/gate_waiting_actions_widget.dart';
import '../widgets/gate_waiting/gate_waiting_body.dart';

class GateWaitingScreen extends StatelessWidget {
  const GateWaitingScreen({super.key});

  GateVisitRequestEntity get _request => GateVisitRequestEntity(
        visitorLetter: LocaleKeys.gateSampleMostafaLetter.tr(),
        visitorName: LocaleKeys.gateSampleMostafaName.tr(),
        visitorLine: LocaleKeys.gateSampleMostafaVisitLine.tr(),
        residentName: LocaleKeys.gateSampleOmarName.tr(),
        residentPhone: '01012345627',
        unit: LocaleKeys.gateSampleVilla27.tr(),
        note: LocaleKeys.gateSampleAcTechnician.tr(),
      );

  @override
  Widget build(BuildContext context) {
    final request = _request;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gateWaitingTitle.tr()),
      body: GateWaitingBody(
        request: request,
        deliveredLine: LocaleKeys.gateSampleOmarDelivered.tr(),
        totalSeconds: 120,
        initialSeconds: 78,
        onTimeUp: () => context.pushReplacement(
            GateRoutes.residentAnswer(GateResidentAnswer.noAnswer)),
        onApprovedPreview: () => context.pushReplacement(
            GateRoutes.residentAnswer(GateResidentAnswer.approved)),
        onRefusedPreview: () => context.pushReplacement(
            GateRoutes.residentAnswer(GateResidentAnswer.refused)),
      ),
      pinned: GateWaitingActionsWidget(
        residentName: request.residentName,
        onCallPressed: () {},
        onCancelPressed: () => context.go(GateRoutes.home),
      ),
    );
  }
}
