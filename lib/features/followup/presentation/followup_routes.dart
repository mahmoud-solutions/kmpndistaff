import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_env.dart';
import 'screens/staff_followup_screens.dart';

import 'screens/followup_by_technician_screen.dart';
import 'screens/followup_home_screen.dart';
import 'screens/followup_more_screen.dart';
import 'screens/followup_rating_screen.dart';
import 'screens/followup_ratings_screen.dart';

abstract final class FollowupRoutes {
  static const String home = '/followup/home';
  static const String ratings = '/followup/ratings';
  static const String byTechnicianSegment = 'by-technician';
  static const String byTechnician = '$home/$byTechnicianSegment';
  static const String idParam = 'id';
  static const String ratingSegment = 'rating/:$idParam';

  static String homeRating(String id) => '$home/rating/$id';

  static String rating(String id) => '$ratings/rating/$id';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffFollowupHomeScreen()
            : const FollowupHomeScreen();
      case 'ratings':
        return AppEnv.hasBackend
            ? const StaffFollowupRatingsScreen()
            : const FollowupRatingsScreen();
      case 'more':
        return const FollowupMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'home' => [
          _ratingRoute(rootNavigatorKey),
          GoRoute(
            path: byTechnicianSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffFollowupByTechnicianScreen()
                : const FollowupByTechnicianScreen(),
          ),
        ],
      'ratings' => [_ratingRoute(rootNavigatorKey)],
      _ => const [],
    };
  }

  static GoRoute _ratingRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: ratingSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? StaffFollowupRatingScreen(
                ratingId: state.pathParameters[idParam] ?? '')
            : FollowupRatingScreen(
                ratingId: state.pathParameters[idParam] ?? ''),
      );
}
