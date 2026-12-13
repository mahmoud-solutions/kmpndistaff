import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/domain/entities/break_kind.dart';
import '../../../shift/presentation/cubit/my_shift_cubit.dart';
import '../../domain/entities/tech_work_order_entity.dart';
import '../../domain/usecases/get_my_tasks.dart';
import '../backend/tech_backend_texts.dart';
import '../cubit/tech_refresh_cubit.dart';
import '../tech_routes.dart';
import '../widgets/tech_tasks/tech_tasks_availability_sheet_widget.dart';
import '../widgets/tech_tasks/tech_tasks_body.dart';

/// «مهامي» with a backend: today's orders from `my_tasks`, the current
/// one (on the way or in progress) on top.
class StaffTechTasksScreen extends StatelessWidget {
  const StaffTechTasksScreen({super.key});

  static const List<String> _pauseReasonCodes = [
    'break',
    'outside_compound',
    'shift_over',
  ];

  void _openTask(BuildContext context, TechWorkOrderEntity order) {
    if (order.trade == 'cleaning') {
      context.push(TechRoutes.cleaning(order.id));
    } else if (order.trade == 'delivery') {
      context.push(TechRoutes.delivery(order.id));
    } else {
      context.push(TechRoutes.task(order.id));
    }
  }

  void _openAvailabilitySheet(BuildContext context) {
    var selectedReason = 0;
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => TechTasksAvailabilitySheetWidget(
        reasons: [
          AppChoiceData(
            icon: AppIcons.coffee,
            title: LocaleKeys.techAvailabilityBreak.tr(),
            line: LocaleKeys.techAvailabilityBreakLine.tr(),
          ),
          AppChoiceData(
            icon: AppIcons.truck,
            title: LocaleKeys.techAvailabilityOutside.tr(),
            line: LocaleKeys.techAvailabilityOutsideLine.tr(),
          ),
          AppChoiceData(
            icon: AppIcons.logOut,
            title: LocaleKeys.techAvailabilityShiftOver.tr(),
            line: LocaleKeys.techAvailabilityShiftOverLine.tr(),
          ),
        ],
        line: LocaleKeys.techAvailabilityTransferLine.tr(),
        onReasonChanged: (index) => selectedReason = index,
        onStopPressed: () async {
          Navigator.pop(sheetContext);
          final failure = await serviceLocator<MyShiftCubit>().startMyBreak(
            BreakKind.techPause,
            reasonCode: _pauseReasonCodes[selectedReason],
          );
          if (!context.mounted) return;
          if (failure != null) {
            context.showFailureMessage(failure);
          } else {
            context.showAppMessage(LocaleKeys.techBackendPaused.tr());
          }
        },
        onCancelPressed: () => Navigator.pop(sheetContext),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<TechWorkOrderEntity>>(
      load: () => serviceLocator<GetMyTasks>()(null),
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(seconds: 30),
      builder: (context, orders, reload) {
        final open = orders.where((order) => !order.status.isFinished).toList();
        final current = open.where((order) => order.isCurrent).firstOrNull ??
            open.firstOrNull;
        return BlocListener<TechRefreshCubit, int>(
          bloc: serviceLocator<TechRefreshCubit>(),
          listener: (_, __) => reload(),
          child: AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TechTasksBody(
                staffName: StaffCompound.nameOr(
                  LocaleKeys.rolesTechTitle.tr(),
                  languageCode: context.locale.languageCode,
                ),
                postLine: LocaleKeys.rolesTechTitle.tr(),
                todayCount: orders.length,
                doneCount: orders.length - open.length,
                currentTask:
                    current == null ? null : TechBackendTexts.row(current),
                laterTasks: [
                  for (final order in orders)
                    if (order.id != current?.id) TechBackendTexts.row(order),
                ],
                onAvailabilityPressed: () => _openAvailabilitySheet(context),
                onTaskPressed: (task) => _openTask(
                  context,
                  orders.firstWhere((order) => order.id == task.id),
                ),
                onReportFaultPressed: () => context.push(TechRoutes.fault),
              ),
              if (orders.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.listChecks,
                  title: LocaleKeys.techBackendNoTasks.tr(),
                  line: LocaleKeys.techBackendNoTasksLine.tr(),
                ),
            ],
          ),
        ),
        );
      },
    );
  }
}
