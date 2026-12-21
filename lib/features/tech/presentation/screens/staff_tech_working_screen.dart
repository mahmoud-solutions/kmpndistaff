import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/call_contact.dart';
import '../../../../core/helpers/helper_functions.dart';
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
import '../../../../core/widgets/app_secondary_button.dart';
import '../../domain/entities/tech_work_order_entity.dart';
import '../../domain/usecases/get_tech_task.dart';
import '../../domain/usecases/mark_work_order_part_arrived.dart';
import '../../domain/usecases/wait_for_work_order_part.dart';
import '../backend/tech_backend_texts.dart';
import '../cubit/tech_part_sheet_cubit.dart';
import '../cubit/tech_refresh_cubit.dart';
import '../tech_routes.dart';
import '../widgets/tech_working/tech_working_body.dart';
import '../widgets/tech_working/tech_working_part_sheet_widget.dart';
import 'staff_tech_task_screen.dart';

/// The work in progress with a backend. «بانتظار قطعة» sends
/// `wo_wait_for_part`; while waiting, the main button is «وصلت القطعة»
/// (`wo_part_arrived`), otherwise «إنهاء المهمة» opens the outcome screen.
class StaffTechWorkingScreen extends StatelessWidget {
  const StaffTechWorkingScreen({super.key, required this.taskId});

  final String taskId;

  static const List<String> _bringers = ['resident', 'technician'];

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techTaskTitle.tr());
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(taskId),
      backRow: backRow,
      builder: (context, order, reload) {
        final residentName =
            order.residentName ?? LocaleKeys.techBackendResident.tr();
        final isWaiting = order.status == WorkOrderStatus.waitingForPart;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: TechWorkingBody(
              workingSince: TechBackendTexts.status(order.status),
              title: TechBackendTexts.title(order),
              description: order.description ?? '',
              facts: StaffTechTaskScreen.factsOf(order),
              residentLetter: firstLetter(residentName),
              residentName: residentName,
              onCallPressed: () =>
                  callContact(context, order.residentPhone),
            ),
            pinned: AppPinnedActions(
              secondary: isWaiting
                  ? null
                  : AppSecondaryButton(
                      label: LocaleKeys.techTaskWaitingPart.tr(),
                      icon: AppIcons.circlePause,
                      onPressed: () => showAppFloatingSheet<void>(
                        context,
                        builder: (sheetContext) => BlocProvider(
                          create: (_) => TechPartSheetCubit(),
                          child: Builder(
                            builder: (cubitContext) {
                              final sheet =
                                  cubitContext.read<TechPartSheetCubit>();
                              return TechWorkingPartSheetWidget(
                                initialPart: '',
                                partController: sheet.partController,
                                options: [
                                  AppChoiceData(
                                    icon: AppIcons.house,
                                    title:
                                        LocaleKeys.techTaskResidentBrings.tr(),
                                    line: LocaleKeys.techTaskResidentBringsLine
                                        .tr(namedArgs: {'name': residentName}),
                                  ),
                                  AppChoiceData(
                                    icon: AppIcons.user,
                                    title: LocaleKeys.techTaskIBring.tr(),
                                    line: LocaleKeys.techTaskIBringLine.tr(),
                                  ),
                                ],
                                onBringerChanged: sheet.selectBringer,
                                onPausePressed: () {
                                  final part = sheet.partController.text.trim();
                                  if (part.isEmpty) {
                                    context.showAppMessage(
                                        LocaleKeys.techBackendTypePart.tr());
                                    return;
                                  }
                                  final bringer = _bringers[sheet.state];
                                  Navigator.pop(sheetContext);
                                  send(
                                    () =>
                                        serviceLocator<WaitForWorkOrderPart>()(
                                      WaitForWorkOrderPartParams(
                                        id: order.id,
                                        partName: part,
                                        broughtBy: bringer,
                                        version: order.version,
                                      ),
                                    ),
                                    onSuccess: (_) {
                                      context.showAppMessage(
                                          LocaleKeys.techBackendPaused.tr());
                                      serviceLocator<TechRefreshCubit>().tasksChanged();
                                      context.go(TechRoutes.tasks);
                                    },
                                  );
                                },
                                onCancelPressed: () =>
                                    Navigator.pop(sheetContext),
                              );
                            },
                          ),
                          ),
                      ),
                    ),
              primary: isWaiting
                  ? AppPrimaryButton(
                      label: LocaleKeys.techBackendPartArrived.tr(),
                      icon: AppIcons.play,
                      isLoading: isBusy,
                      onPressed: () => send(
                        () => serviceLocator<MarkWorkOrderPartArrived>()(
                          MarkWorkOrderPartArrivedParams(
                              id: order.id, version: order.version),
                        ),
                        onSuccess: (_) {
                          context.showAppMessage(
                              LocaleKeys.techBackendResumed.tr());
                          reload();
                        },
                      ),
                    )
                  : AppPrimaryButton(
                      label: LocaleKeys.techTaskFinish.tr(),
                      icon: AppIcons.flag,
                      onPressed: () => context.push(TechRoutes.done(order.id)),
                    ),
            ),
          ),
        );
      },
    );
  }
}
