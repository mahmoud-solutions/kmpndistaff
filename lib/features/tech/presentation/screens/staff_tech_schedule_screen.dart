import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../domain/entities/tech_work_order_entity.dart';
import '../../domain/usecases/get_my_tasks.dart';
import '../backend/tech_backend_texts.dart';
import '../tech_routes.dart';
import '../widgets/tech_schedule/tech_schedule_body.dart';

/// «الجدول» with a backend: `my_tasks` of today and the next four days.
class StaffTechScheduleScreen extends StatefulWidget {
  const StaffTechScheduleScreen({super.key});

  @override
  State<StaffTechScheduleScreen> createState() =>
      _StaffTechScheduleScreenState();
}

class _StaffTechScheduleScreenState extends State<StaffTechScheduleScreen> {
  int _dayIndex = 0;

  DateTime _dayAt(int index) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + index);
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final days = [
      for (var i = 0; i < 5; i++)
        i == 0
            ? LocaleKeys.commonToday.tr()
            : DateFormat('EEEE', languageCode).format(_dayAt(i)),
    ];
    return AppLoadView<List<TechWorkOrderEntity>>(
      key: ValueKey(_dayIndex),
      load: () => serviceLocator<GetMyTasks>()(_dayAt(_dayIndex)),
      hasTabBar: true,
      builder: (context, orders, reload) => AppScaffold(
        hasTabBar: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TechScheduleBody(
              shiftLine: LocaleKeys.techScheduleSubtitle.tr(namedArgs: {
                'range': days[_dayIndex],
              }),
              days: days,
              tasks: [for (final order in orders) TechBackendTexts.row(order)],
              onTaskPressed: (task) =>
                  context.push(TechRoutes.scheduleTask(task.id)),
              onDaySelected: (index) => setState(() => _dayIndex = index),
              initialDayIndex: _dayIndex,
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
  }
}
