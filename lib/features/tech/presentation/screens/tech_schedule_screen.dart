import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/tech_task_entity.dart';
import '../tech_routes.dart';
import '../widgets/tech_schedule/tech_schedule_body.dart';

class TechScheduleScreen extends StatelessWidget {
  const TechScheduleScreen({super.key});

  List<String> get _days => [
        LocaleKeys.commonToday.tr(),
        LocaleKeys.techSampleTomorrow.tr(),
        LocaleKeys.techSampleSaturday.tr(),
        LocaleKeys.techSampleSunday.tr(),
        LocaleKeys.techSampleMonday.tr(),
      ];

  List<TechTaskEntity> get _tasks => [
        TechTaskEntity(
          id: 'bathroom-leak',
          icon: AppIcons.circleCheck,
          title: LocaleKeys.techSampleBathroomLeak.tr(),
          line: LocaleKeys.techScheduleFinishedAt
              .tr(namedArgs: {'time': formatClock('09:10')}),
          time: formatClock('08:30'),
        ),
        TechTaskEntity(
          id: 'kitchen-leak',
          icon: AppIcons.wrench,
          title: LocaleKeys.techSampleKitchenLeak.tr(),
          line: LocaleKeys.techSampleKitchenLeakWorking.tr(),
          time: formatClock('10:00'),
        ),
        TechTaskEntity(
          id: 'sink-seal',
          icon: AppIcons.wrench,
          title: LocaleKeys.techSampleT2.tr(),
          line: LocaleKeys.techSampleT2Line.tr(),
          time: formatClock('12:00'),
        ),
        TechTaskEntity(
          id: 'water-pressure',
          icon: AppIcons.gauge,
          title: LocaleKeys.techSampleT3.tr(),
          line: LocaleKeys.techSampleT3Line.tr(),
          time: formatClock('14:00'),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: TechScheduleBody(
        shiftLine: LocaleKeys.techScheduleSubtitle
            .tr(namedArgs: {'range': formatTimeRange('08:00', '16:00')}),
        days: _days,
        tasks: _tasks,
        onTaskPressed: (task) => context.push(TechRoutes.scheduleTask(task.id)),
      ),
    );
  }
}
