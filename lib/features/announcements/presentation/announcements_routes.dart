import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_env.dart';
import 'screens/staff_announcements_screens.dart';
import '../../gate/presentation/screens/staff_gate_notifications_screen.dart'; //
import '../domain/entities/announcement_audience_entity.dart'; //
import '../helpers/announcements_helpers.dart'; //
import 'screens/announcements_audience/announcements_audience_page.dart'; //
import 'screens/announcements_detail/announcements_detail_page.dart'; //
import 'screens/announcements_new/announcements_new_page.dart'; //
import 'screens/announcements_read_rate/announcements_read_rate_page.dart'; //

import 'screens/announcements_home_screen.dart';
import 'screens/announcements_list_screen.dart';
import 'screens/announcements_more_screen.dart';
import 'screens/announcements_new_screen.dart';

abstract final class AnnouncementsRoutes {
  static const String home = '/announcements/home';
  static const String posts = '/announcements/posts';
  static const String newSegment = 'new';
  static const String newAnnouncement = '$home/$newSegment';
  static const String scheduledPosts = '$posts?filter=1'; //
  static const String readRateSegment = 'read-rate'; //
  static const String readRate = '$home/$readRateSegment'; //
  static const String audienceSegment = 'audience'; //
  static const String audience = '$home/$audienceSegment'; //
  static const String notificationsSegment = 'notifications'; //
  static const String notifications = '$home/$notificationsSegment'; //
  static const String detailSegment = 'announcement/:id'; //
  static String homeDetail(int id) => '$home/announcement/$id'; //
  static String postDetail(int id) => '$posts/announcement/$id'; //

  static GoRoute _detailRoute(GlobalKey<NavigatorState> rootNavigatorKey) => //
      GoRoute( //
        path: detailSegment, //
        parentNavigatorKey: rootNavigatorKey, //
        builder: (context, state) => AnnouncementsDetailPage( //
            announcementId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0), //
      ); //

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffAnnouncementsHomeScreen()
            : const AnnouncementsHomeScreen();
      case 'posts':
        final filterIndex = //
            int.tryParse(state.uri.queryParameters['filter'] ?? '') ?? 0; //
        return AppEnv.hasBackend
            ? StaffAnnouncementsListScreen( //
                key: ValueKey(filterIndex), initialFilterIndex: filterIndex) //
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
                ? const AnnouncementsNewPage() //
                : const AnnouncementsNewScreen(),
          ),
          GoRoute( //
            path: audienceSegment, //
            parentNavigatorKey: rootNavigatorKey, //
            builder: (context, state) => AnnouncementsAudiencePage( //
              initialAudience: state.extra is AnnouncementAudienceEntity //
                  ? state.extra! as AnnouncementAudienceEntity //
                  : getAllResidentsAudience(), //
            ), //
          ), //
          GoRoute( //
            path: readRateSegment, //
            parentNavigatorKey: rootNavigatorKey, //
            builder: (context, state) => const AnnouncementsReadRatePage(), //
          ), //
          GoRoute( //
            path: notificationsSegment, //
            parentNavigatorKey: rootNavigatorKey, //
            builder: (context, state) => const StaffGateNotificationsScreen(), //
          ), //
          _detailRoute(rootNavigatorKey), //
        ],
      'posts' => [_detailRoute(rootNavigatorKey)], //
      _ => const [],
    };
  }
}
