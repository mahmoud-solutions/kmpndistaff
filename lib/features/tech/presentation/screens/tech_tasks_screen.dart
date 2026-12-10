import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/tech_task_entity.dart';
import '../tech_routes.dart';
import '../widgets/tech_tasks/tech_tasks_availability_sheet_widget.dart';
import '../widgets/tech_tasks/tech_tasks_body.dart';

class TechTasksScreen extends StatelessWidget {
  const TechTasksScreen({super.key});

  TechTaskEntity get _currentTask => TechTaskEntity(
        id: 'kitchen-leak',
        icon: AppIcons.wrench,
        title: LocaleKeys.techSampleKitchenLeak.tr(),
        line: LocaleKeys.techSampleKitchenLeakLine.tr(),
        time: LocaleKeys.techHomeWalkMinutes
            .tr(namedArgs: {'count': ltrIsolate('4')}),
      );

  List<TechTaskEntity> get _laterTasks => [
        TechTaskEntity(
          id: 'tap-cartridge',
          icon: AppIcons.circlePause,
          title: LocaleKeys.techSampleT1.tr(),
          line: LocaleKeys.techSampleT1Line.tr(),
          time: LocaleKeys.techSampleYesterday.tr(),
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

  List<AppChoiceData> get _pauseReasons => [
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
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: TechTasksBody(
        staffName: LocaleKeys.rolesTechStaff.tr(),
        postLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.rolesTechTitle.tr(),
            'post': LocaleKeys.rolesTechPost.tr()
          },
        ),
        todayCount: 4,
        doneCount: 1,
        currentTask: _currentTask,
        laterTasks: _laterTasks,
        onAvailabilityPressed: () => showAppFloatingSheet<void>(
          context,
          builder: (sheetContext) => TechTasksAvailabilitySheetWidget(
            reasons: _pauseReasons,
            line: LocaleKeys.techSampleAvailabilityLine.tr(),
            onStopPressed: () => Navigator.pop(sheetContext),
            onCancelPressed: () => Navigator.pop(sheetContext),
          ),
        ),
        onTaskPressed: (task) => context.push(TechRoutes.task(task.id)),
        onTodayLongPressed: () => context.push(TechRoutes.delivery('parcel')),
        onDoneLongPressed: () => context.push(TechRoutes.cleaning('pool')),
        onReportFaultPressed: () => context.push(TechRoutes.fault),
      ),
    );
  }
}
