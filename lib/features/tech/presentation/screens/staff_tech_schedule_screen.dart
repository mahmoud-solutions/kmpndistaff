import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/helpers/load_all.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/presentation/selection_cubit.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../domain/entities/tech_work_order_entity.dart';
import '../../domain/usecases/get_my_tasks.dart';
import '../backend/tech_backend_texts.dart';
import '../cubit/tech_refresh_cubit.dart';
import '../tech_routes.dart';
import '../widgets/tech_schedule/tech_schedule_body.dart';

class StaffTechScheduleScreen extends StatelessWidget {
  const StaffTechScheduleScreen({super.key});

  static const int _dayCount = 5;

  static DateTime _dayAt(int index) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + index);
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final dayNames = [
      for (var i = 0; i < _dayCount; i++)
        i == 0
            ? LocaleKeys.commonToday.tr()
            : DateFormat('EEEE', languageCode).format(_dayAt(i)),
    ];
    return AppLoadView<List<List<TechWorkOrderEntity>>>(
      load: () => loadAll([
        for (var i = 0; i < _dayCount; i++)
          serviceLocator<GetMyTasks>()(_dayAt(i)),
      ]),
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, days, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, dayIndex) {
            final orders = days[dayIndex];
            return BlocListener<TechRefreshCubit, int>(
              bloc: serviceLocator<TechRefreshCubit>(),
              listener: (_, __) => reload(),
              child: AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TechScheduleBody(
                    shiftLine: LocaleKeys.techScheduleSubtitle
                        .tr(namedArgs: {'range': dayNames[dayIndex]}),
                    days: [
                      for (var i = 0; i < _dayCount; i++)
                        '${dayNames[i]} ${ltrIsolate('${days[i].length}')}',
                    ],
                    tasks: [
                      for (final order in orders) TechBackendTexts.row(order),
                    ],
                    onTaskPressed: (task) async {
                      await context.push(TechRoutes.scheduleTask(task.id));
                      await reload();
                    },
                    onDaySelected: context.read<SelectionCubit>().select,
                    initialDayIndex: dayIndex,
                  ),
                  if (orders.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.calendar,
                      title: LocaleKeys.techBackendNoTasks.tr(),
                      line: LocaleKeys.techBackendNoTasksLine.tr(),
                    ),
                ],
              ),
            ),
            );
          },
        ),
      ),
    );
  }
}
