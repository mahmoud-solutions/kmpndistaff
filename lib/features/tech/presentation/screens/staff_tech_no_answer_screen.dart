import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/tech_work_order_entity.dart';
import '../../domain/usecases/get_tech_task.dart';
import '../../domain/usecases/mark_work_order_resident_absent.dart';
import '../cubit/tech_refresh_cubit.dart';
import '../tech_routes.dart';
import '../widgets/tech_no_answer/tech_no_answer_body.dart';

/// «الساكن غير موجود» with a backend: `wo_resident_absent` with one of the
/// three reasons; the order goes to the planner.
class StaffTechNoAnswerScreen extends StatefulWidget {
  const StaffTechNoAnswerScreen({super.key, required this.taskId});

  final String taskId;

  @override
  State<StaffTechNoAnswerScreen> createState() =>
      _StaffTechNoAnswerScreenState();
}

class _StaffTechNoAnswerScreenState extends State<StaffTechNoAnswerScreen> {
  static const List<String> _reasonCodes = [
    'nobody_there',
    'asked_to_postpone',
    'door_locked',
  ];

  int _reasonIndex = 0;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techNoAnswerTitle.tr());
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(widget.taskId),
      backRow: backRow,
      builder: (context, order, reload) {
        final residentName =
            order.residentName ?? LocaleKeys.techBackendResident.tr();
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: TechNoAnswerBody(
              title: LocaleKeys.techNoAnswerCantEnter
                  .tr(namedArgs: {'unit': order.unitName ?? order.place ?? ''}),
              line: LocaleKeys.techNoAnswerCalledLine
                  .tr(namedArgs: {'name': residentName}),
              reasons: [
                AppChoiceData(
                    icon: AppIcons.userX,
                    title: LocaleKeys.techNoAnswerNobody.tr(),
                    line: LocaleKeys.techNoAnswerNobodyLine.tr()),
                AppChoiceData(
                  icon: AppIcons.calendarClock,
                  title: LocaleKeys.techNoAnswerPostpone.tr(),
                  line: LocaleKeys.techNoAnswerPostponeLine.tr(),
                ),
                AppChoiceData(
                    icon: AppIcons.lock,
                    title: LocaleKeys.techNoAnswerLocked.tr(),
                    line: LocaleKeys.techNoAnswerLockedLine.tr()),
              ],
              onReasonChanged: (index) => _reasonIndex = index,
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.techNoAnswerHint
                  .tr(namedArgs: {'name': residentName}),
              primary: AppPrimaryButton(
                label: LocaleKeys.techNoAnswerLog.tr(),
                icon: AppIcons.calendarCheck,
                isLoading: isBusy,
                onPressed: () => send(
                  () => serviceLocator<MarkWorkOrderResidentAbsent>()(
                    MarkWorkOrderResidentAbsentParams(
                      id: order.id,
                      reason: _reasonCodes[_reasonIndex],
                      version: order.version,
                    ),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.techBackendSentToPlanner.tr());
                    serviceLocator<TechRefreshCubit>().tasksChanged();
                    context.go(TechRoutes.tasks);
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
