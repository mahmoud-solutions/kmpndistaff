import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_fact_entity.dart';
import '../../domain/entities/gate_resident_answer.dart';
import '../../domain/entities/gate_visit_request_entity.dart';
import '../gate_routes.dart';
import '../widgets/gate_resident_answer/gate_resident_answer_actions_widget.dart';
import '../widgets/gate_resident_answer/gate_resident_answer_body.dart';

class GateResidentAnswerScreen extends StatelessWidget {
  const GateResidentAnswerScreen({super.key, required this.answer});

  final GateResidentAnswer answer;

  GateVisitRequestEntity get _request => GateVisitRequestEntity(
        visitorLetter: LocaleKeys.gateSampleMostafaLetter.tr(),
        visitorName: LocaleKeys.gateSampleMostafaName.tr(),
        visitorLine: LocaleKeys.gateSampleMostafaVisitLine.tr(),
        residentName: LocaleKeys.gateSampleOmarName.tr(),
        residentPhone: '01012345627',
        unit: LocaleKeys.gateSampleVilla27.tr(),
        note: LocaleKeys.gateSampleAcTechnician.tr(),
      );

  List<GateFactEntity> _facts(GateVisitRequestEntity request) =>
      switch (answer) {
        GateResidentAnswer.approved => [
            GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateAnswerApprovalTime.tr(),
                value: formatClock('16:05')),
            GateFactEntity(
                icon: AppIcons.pencil,
                label: LocaleKeys.gateWaitingNote.tr(),
                value: request.note),
          ],
        GateResidentAnswer.refused => [
            GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateAnswerRefusalTime.tr(),
                value: formatClock('16:06')),
            GateFactEntity(
                icon: AppIcons.house,
                label: LocaleKeys.gateWaitingUnit.tr(),
                value: request.unit),
          ],
        GateResidentAnswer.noAnswer => [
            GateFactEntity(
                icon: AppIcons.user,
                label: LocaleKeys.gateWaitingVisitor.tr(),
                value: request.visitorName),
            GateFactEntity(
                icon: AppIcons.house,
                label: LocaleKeys.gateWaitingUnit.tr(),
                value: request.unit),
            GateFactEntity(
              icon: AppIcons.phone,
              label: LocaleKeys.gateAnswerResidentPhone.tr(),
              value: formatPhone(request.residentPhone),
            ),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final request = _request;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gateAnswerTitle.tr()),
      body: GateResidentAnswerBody(
          answer: answer, request: request, facts: _facts(request)),
      pinned: GateResidentAnswerActionsWidget(
        answer: answer,
        residentName: request.residentName,
        onPrimaryPressed: switch (answer) {
          GateResidentAnswer.approved => () => context.go(GateRoutes.home),
          GateResidentAnswer.refused => () => context.go(GateRoutes.scanner),
          GateResidentAnswer.noAnswer => () {},
        },
        onSecondaryPressed: () => context.go(GateRoutes.home),
      ),
    );
  }
}
