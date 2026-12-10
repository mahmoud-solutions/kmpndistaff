import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_env.dart';
import 'screens/staff_announcements_screens.dart';

import 'screens/announcements_home_screen.dart';
import 'screens/announcements_list_screen.dart';
import 'screens/announcements_more_screen.dart';
import 'screens/announcements_new_screen.dart';

abstract final class AnnouncementsRoutes {
  static const String home = '/announcements/home';
  static const String posts = '/announcements/posts';
  static const String newSegment = 'new';
  static const String newAnnouncement = '$home/$newSegment';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffAnnouncementsHomeScreen()
            : const AnnouncementsHomeScreen();
      case 'posts':
        return AppEnv.hasBackend
            ? const StaffAnnouncementsListScreen()
            : const AnnouncementsListScreen();
      case 'more':
        return const AnnouncementsMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'home' => [
          GoRoute(
            path: newSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffAnnouncementsNewScreen()
                : const AnnouncementsNewScreen(),
          ),
        ],
      _ => const [],
    };
  }
}
