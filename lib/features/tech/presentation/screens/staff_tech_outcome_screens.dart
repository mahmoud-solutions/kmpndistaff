import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import '../../domain/usecases/finish_work_order.dart';
import '../../domain/usecases/get_tech_task.dart';
import '../cubit/tech_note_form_cubit.dart';
import '../cubit/tech_refresh_cubit.dart';
import '../tech_routes.dart';
import '../widgets/tech_done/tech_done_body.dart';

/// «إنهاء المهمة» with a backend: solved closes the order with
/// `wo_finish(true)`; not solved opens the reason screen.
class StaffTechDoneScreen extends StatelessWidget {
  const StaffTechDoneScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techDoneTitle.tr());
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(taskId),
      backRow: backRow,
      builder: (context, order, reload) => BlocProvider(
        create: (_) => TechNoteFormCubit(),
        child: BlocBuilder<TechNoteFormCubit, int>(
          builder: (context, selectedIndex) => AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: TechDoneBody(
              outcomes: [
                AppChoiceData(
                    icon: AppIcons.circleCheck,
                    title: LocaleKeys.techDoneSolved.tr(),
                    line: LocaleKeys.techDoneSolvedLine.tr()),
                AppChoiceData(
                    icon: AppIcons.circleX,
                    title: LocaleKeys.techDoneNotSolved.tr(),
                    line: LocaleKeys.techDoneNotSolvedLine.tr()),
              ],
              onOutcomeChanged: context.read<TechNoteFormCubit>().select,
              noteController:
                  context.read<TechNoteFormCubit>().noteController,
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.techDoneHint.tr(),
              primary: AppPrimaryButton(
                label: LocaleKeys.techDoneTitle.tr(),
                icon: AppIcons.check,
                isLoading: isBusy,
                onPressed: () {
                  if (selectedIndex != 0) {
                    context.pushReplacement(TechRoutes.blocked(order.id));
                    return;
                  }
                  send(
                    () => serviceLocator<FinishWorkOrder>()(
                      FinishWorkOrderParams(
                        id: order.id,
                        solved: true,
                        note: context
                            .read<TechNoteFormCubit>()
                            .noteController
                            .text,
                        version: order.version,
                      ),
                    ),
                    onSuccess: (_) {
                      context
                          .showAppMessage(LocaleKeys.techBackendFinished.tr());
                      serviceLocator<TechRefreshCubit>().tasksChanged();
                      context.go(TechRoutes.tasks);
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
