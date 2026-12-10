import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_env.dart';
import '../domain/entities/facility_backend_entities.dart';
import 'screens/staff_facilities_action_screens.dart';
import 'screens/staff_facilities_screens.dart';

import '../domain/entities/facilities_scan_status.dart';
import 'screens/facilities_bookings_screen.dart';
import 'screens/facilities_close_screen.dart';
import 'screens/facilities_counter_screen.dart';
import 'screens/facilities_facility_screen.dart';
import 'screens/facilities_list_screen.dart';
import 'screens/facilities_more_screen.dart';
import 'screens/facilities_scan_result_screen.dart';
import 'screens/facilities_scanner_screen.dart';
import 'screens/facilities_today_screen.dart';

abstract final class FacilitiesRoutes {
  static const String today = '/facilities/today';
  static const String bookings = '/facilities/bookings';
  static const String list = '/facilities/facilities';
  static const String scannerSegment = 'scanner';
  static const String scanner = '$today/$scannerSegment';
  static const String counterSegment = 'counter';
  static const String todayCounter = '$today/$counterSegment';
  static const String closeSegment = 'close';
  static const String statusParam = 'status';
  static const String resultSegment = 'result/:$statusParam';
  static const String idParam = 'id';
  static const String facilitySegment = 'facility/:$idParam';

  static String result(FacilitiesScanStatus status,
          {String basePath = today}) =>
      '$basePath/result/${status.name}';

  static String facility(String id) => '$list/facility/$id';

  static String facilityCounter(String id) => '${facility(id)}/$counterSegment';

  static String facilityScanner(String id) => '${facility(id)}/$scannerSegment';

  static String close(String id) => '${facility(id)}/$closeSegment';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'today':
        return AppEnv.hasBackend
            ? const StaffFacilitiesTodayScreen()
            : const FacilitiesTodayScreen();
      case 'bookings':
        return AppEnv.hasBackend
            ? const StaffFacilitiesBookingsScreen()
            : const FacilitiesBookingsScreen();
      case 'facilities':
        return AppEnv.hasBackend
            ? const StaffFacilitiesListScreen()
            : const FacilitiesListScreen();
      case 'more':
        return const FacilitiesMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'today' => [
          GoRoute(
            path: scannerSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffFacilitiesScannerScreen()
                : const FacilitiesScannerScreen(),
          ),
          _resultRoute(rootNavigatorKey),
          _counterRoute(rootNavigatorKey),
        ],
      'facilities' => [
          GoRoute(
            path: facilitySegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffFacilitiesFacilityScreen(facilityId: _id(state))
                : FacilitiesFacilityScreen(facilityId: _id(state)),
            routes: [
              _counterRoute(rootNavigatorKey),
              GoRoute(
                path: closeSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => AppEnv.hasBackend
                    ? StaffFacilitiesCloseScreen(facilityId: _id(state))
                    : FacilitiesCloseScreen(facilityId: _id(state)),
              ),
              GoRoute(
                path: scannerSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => AppEnv.hasBackend
                    ? const StaffFacilitiesScannerScreen()
                    : FacilitiesScannerScreen(basePath: facility(_id(state))),
              ),
              _resultRoute(rootNavigatorKey),
            ],
          ),
        ],
      _ => const [],
    };
  }

  static String _id(GoRouterState state) => state.pathParameters[idParam] ?? '';

  static GoRoute _resultRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: resultSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final booking = state.extra;
          return booking is FacilityBookingEntity
              ? StaffFacilitiesBookingResultScreen(booking: booking)
              : FacilitiesScanResultScreen(
                  status: FacilitiesScanStatus.fromName(
                      state.pathParameters[statusParam]));
        },
      );

  static GoRoute _counterRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: counterSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? StaffFacilitiesCounterScreen(facilityId: _id(state))
            : const FacilitiesCounterScreen(),
      );
}
