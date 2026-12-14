import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'screens/planner_decision_screen.dart';
import 'screens/planner_due_screen.dart';
import 'screens/planner_home_screen.dart';
import 'screens/planner_more_screen.dart';
import 'screens/planner_new_task_screen.dart';
import 'screens/planner_recurring_screen.dart';
import 'screens/planner_task_screen.dart';
import 'screens/planner_tasks_screen.dart';
import 'screens/planner_technicians_screen.dart';
import '../../../core/config/app_env.dart';
import '../../gate/presentation/screens/gate_notifications_screen.dart';
import '../../gate/presentation/screens/staff_gate_notifications_screen.dart';
import 'screens/staff_planner_due_screen.dart';
import 'screens/staff_planner_screens.dart';
import 'screens/staff_planner_task_screen.dart';

abstract final class PlannerRoutes {
  static const String home = '/planner/home';
  static const String tasks = '/planner/tasks';
  static const String more = '/planner/more';
  static const String newTaskSegment = 'new-task';
  static const String newTask = '$home/$newTaskSegment';
  static const String notificationsSegment = 'notifications';
  static const String notifications = '$home/$notificationsSegment';
  static const String filterParam = 'filter';
  static const String dueTimesSegment = 'due-times';
  static const String dueTimes = '$more/$dueTimesSegment';
  static const String recurringSegment = 'recurring';
  static const String recurring = '$more/$recurringSegment';
  static const String idParam = 'id';
  static const String decisionSegment = 'decision/:$idParam';
  static const String taskSegment = 'task/:$idParam';

  static String decision(String id) => '$home/decision/$id';

  static String task(String id) => '$tasks/task/$id';

  static String tasksFiltered(int filterIndex) =>
      '$tasks?$filterParam=$filterIndex';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffPlannerHomeScreen()
            : const PlannerHomeScreen();
      case 'tasks':
        return AppEnv.hasBackend
            ? StaffPlannerTasksScreen(
                key: ValueKey(state.uri.queryParameters[filterParam]),
                initialFilterIndex: int.tryParse(
                        state.uri.queryParameters[filterParam] ?? '') ??
                    0)
            : const PlannerTasksScreen();
      case 'technicians':
        return AppEnv.hasBackend
            ? const StaffPlannerTechniciansScreen()
            : const PlannerTechniciansScreen();
      case 'more':
        return const PlannerMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'home' => [
          GoRoute(
            path: newTaskSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffPlannerNewTaskScreen()
                : const PlannerNewTaskScreen(),
          ),
          GoRoute(
            path: notificationsSegment,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffGateNotificationsScreen()
                : const GateNotificationsScreen(),
          ),
          GoRoute(
            path: decisionSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffPlannerDecisionScreen(
                    orderId: state.pathParameters[idParam] ?? '')
                : PlannerDecisionScreen(
                    taskId: state.pathParameters[idParam] ?? ''),
          ),
        ],
      'tasks' => [
          GoRoute(
            path: taskSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffPlannerTaskScreen(
                    taskId: state.pathParameters[idParam] ?? '')
                : PlannerTaskScreen(
                    taskId: state.pathParameters[idParam] ?? ''),
          ),
        ],
      'more' => [
          GoRoute(
            path: dueTimesSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffPlannerDueScreen()
                : const PlannerDueScreen(),
          ),
          GoRoute(
            path: recurringSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffPlannerRecurringScreen()
                : const PlannerRecurringScreen(),
          ),
        ],
      _ => const [],
    };
  }
}
