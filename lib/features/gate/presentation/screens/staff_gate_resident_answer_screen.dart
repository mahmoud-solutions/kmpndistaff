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
import '../../domain/entities/gate_resident_answer.dart';
import '../../domain/entities/gate_visit_request_entity.dart';
import '../../domain/usecases/admit_walkin.dart';
import '../../domain/usecases/log_walkin_no_answer.dart';
import '../backend/gate_walkin_session.dart';
import '../gate_routes.dart';
import '../widgets/gate_resident_answer/gate_resident_answer_actions_widget.dart';
import '../widgets/gate_resident_answer/gate_resident_answer_body.dart';

/// The resident's answer with a backend. Approved: `admit_walkin`.
/// Refused: already logged by the server. No answer: after calling the
/// resident, «تسجيل الرفض» calls `log_walkin_no_answer`.
class StaffGateResidentAnswerScreen extends StatelessWidget {
  const StaffGateResidentAnswerScreen({
    super.key,
    required this.answer,
    required this.session,
  });

  final GateResidentAnswer answer;
  final GateWalkinSession session;

  GateVisitRequestEntity get _request => GateVisitRequestEntity(
        visitorLetter: firstLetter(session.visitorName),
        visitorName: session.visitorName,
        visitorLine: session.resident.unitName ?? '',
        residentName: session.resident.name,
        residentPhone:
            session.request.hostPhone ?? session.resident.maskedPhone ?? '',
        unit: session.resident.unitName ?? '',
        note: session.note ?? '',
      );

  List<GateFactEntity> _facts(GateVisitRequestEntity request) {
    final now = formatClock(clockOf(DateTime.now()));
    return switch (answer) {
      GateResidentAnswer.approved => [
          GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateAnswerApprovalTime.tr(),
              value: now),
          if (request.note.isNotEmpty)
            GateFactEntity(
                icon: AppIcons.pencil,
                label: LocaleKeys.gateWaitingNote.tr(),
                value: request.note),
        ],
      GateResidentAnswer.refused => [
          GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateAnswerRefusalTime.tr(),
              value: now),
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
          if (request.residentPhone.isNotEmpty)
            GateFactEntity(
              icon: AppIcons.phone,
              label: LocaleKeys.gateAnswerResidentPhone.tr(),
              value: formatPhone(request.residentPhone),
            ),
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final request = _request;
    final requestId = session.request.requestId;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.gateAnswerTitle.tr()),
        body: GateResidentAnswerBody(
            answer: answer, request: request, facts: _facts(request)),
        pinned: GateResidentAnswerActionsWidget(
          answer: answer,
          residentName: request.residentName,
          onPrimaryPressed: switch (answer) {
            GateResidentAnswer.approved => () => send(
                  () => serviceLocator<AdmitWalkin>()(requestId),
                  onSuccess: (_) {
                    context.showAppMessage(LocaleKeys.gateBackendAdmitted.tr());
                    context.go(GateRoutes.home);
                  },
                ),
            GateResidentAnswer.refused => () => context.go(GateRoutes.home),
            GateResidentAnswer.noAnswer => () {},
          },
          onSecondaryPressed: () => send(
            () => serviceLocator<LogWalkinNoAnswer>()(requestId),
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
