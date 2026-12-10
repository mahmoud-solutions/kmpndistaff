import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_env.dart';
import 'screens/staff_tech_blocked_screen.dart';
import 'screens/staff_tech_cleaning_screen.dart';
import 'screens/staff_tech_delivery_screen.dart';
import 'screens/staff_tech_fault_screen.dart';
import 'screens/staff_tech_no_answer_screen.dart';
import 'screens/staff_tech_outcome_screens.dart';
import 'screens/staff_tech_schedule_screen.dart';
import 'screens/staff_tech_task_screen.dart';
import 'screens/staff_tech_tasks_screen.dart';
import 'screens/staff_tech_working_screen.dart';

import '../../../core/roles/staff_role.dart';
import '../../staff_more/presentation/screens/staff_more_screen.dart';
import '../domain/entities/tech_task_stage.dart';
import 'screens/tech_blocked_screen.dart';
import 'screens/tech_cleaning_screen.dart';
import 'screens/tech_delivery_screen.dart';
import 'screens/tech_done_screen.dart';
import 'screens/tech_fault_screen.dart';
import 'screens/tech_no_answer_screen.dart';
import 'screens/tech_schedule_screen.dart';
import 'screens/tech_task_screen.dart';
import 'screens/tech_tasks_screen.dart';
import 'screens/tech_working_screen.dart';

abstract final class TechRoutes {
  static const String tasks = '/tech/tasks';
  static const String schedule = '/tech/schedule';
  static const String idParam = 'id';
  static const String stageQuery = 'stage';
  static const String taskSegment = 'task/:$idParam';
  static const String workingSegment = 'working/:$idParam';
  static const String doneSegment = 'done/:$idParam';
  static const String blockedSegment = 'blocked/:$idParam';
  static const String noAnswerSegment = 'no-answer/:$idParam';
  static const String deliverySegment = 'delivery/:$idParam';
  static const String cleaningSegment = 'cleaning/:$idParam';
  static const String faultSegment = 'fault';
  static const String fault = '$tasks/$faultSegment';

  static String task(String id,
          {TechTaskStage stage = TechTaskStage.assigned}) =>
      stage == TechTaskStage.assigned
          ? '$tasks/task/$id'
          : '$tasks/task/$id?$stageQuery=${stage.queryValue}';

  static String scheduleTask(String id) => '$schedule/task/$id';

  static String working(String id) => '$tasks/working/$id';

  static String done(String id) => '$tasks/done/$id';

  static String blocked(String id) => '$tasks/blocked/$id';

  static String noAnswer(String id) => '$tasks/no-answer/$id';

  static String delivery(String id) => '$tasks/delivery/$id';

  static String cleaning(String id) => '$tasks/cleaning/$id';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'more':
        return const StaffMoreScreen(role: StaffRole.tech);
      case 'tasks':
        return AppEnv.hasBackend
            ? const StaffTechTasksScreen()
            : const TechTasksScreen();
      case 'schedule':
        return AppEnv.hasBackend
            ? const StaffTechScheduleScreen()
            : const TechScheduleScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    if (segment != 'tasks' && segment != 'schedule') return const [];
    return [
      GoRoute(
        path: taskSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? StaffTechTaskScreen(taskId: state.pathParameters[idParam] ?? '')
            : TechTaskScreen(
                taskId: state.pathParameters[idParam] ?? '',
                stage: TechTaskStage.fromQuery(
                    state.uri.queryParameters[stageQuery]),
              ),
      ),
      if (segment == 'tasks')
        GoRoute(
          path: workingSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffTechWorkingScreen(
                  taskId: state.pathParameters[idParam] ?? '')
              : TechWorkingScreen(taskId: state.pathParameters[idParam] ?? ''),
        ),
      if (segment == 'tasks')
        GoRoute(
          path: faultSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffTechFaultScreen()
              : const TechFaultScreen(),
        ),
      if (segment == 'tasks')
        GoRoute(
          path: doneSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffTechDoneScreen(taskId: state.pathParameters[idParam] ?? '')
              : TechDoneScreen(taskId: state.pathParameters[idParam] ?? ''),
        ),
      if (segment == 'tasks')
        GoRoute(
          path: blockedSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffTechBlockedScreen(
                  taskId: state.pathParameters[idParam] ?? '')
              : TechBlockedScreen(taskId: state.pathParameters[idParam] ?? ''),
        ),
      if (segment == 'tasks')
        GoRoute(
          path: noAnswerSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffTechNoAnswerScreen(
                  taskId: state.pathParameters[idParam] ?? '')
              : TechNoAnswerScreen(taskId: state.pathParameters[idParam] ?? ''),
        ),
      if (segment == 'tasks')
        GoRoute(
          path: deliverySegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffTechDeliveryScreen(
                  taskId: state.pathParameters[idParam] ?? '')
              : TechDeliveryScreen(taskId: state.pathParameters[idParam] ?? ''),
        ),
      if (segment == 'tasks')
        GoRoute(
          path: cleaningSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffTechCleaningScreen(
                  taskId: state.pathParameters[idParam] ?? '')
              : TechCleaningScreen(taskId: state.pathParameters[idParam] ?? ''),
        ),
    ];
  }
}
