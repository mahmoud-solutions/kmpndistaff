import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_env.dart';
import 'screens/staff_desk_identity_screen.dart';
import 'screens/staff_desk_match_screen.dart';
import 'screens/staff_desk_new_parcel_screen.dart';

import 'screens/desk_found_item_screen.dart';
import 'screens/desk_home_screen.dart';
import 'screens/desk_identity_screen.dart';
import 'screens/desk_lost_screen.dart';
import 'screens/desk_match_screen.dart';
import 'screens/desk_more_screen.dart';
import 'screens/desk_new_parcel_screen.dart';
import 'screens/desk_parcel_screen.dart';
import 'screens/desk_parcels_screen.dart';
import '../domain/entities/desk_backend_entities.dart';
import 'screens/staff_desk_screens.dart';

abstract final class DeskRoutes {
  static const String home = '/desk/home';
  static const String parcels = '/desk/parcels';
  static const String lost = '/desk/lost';
  static const String newParcelSegment = 'new-parcel';
  static const String newParcel = '$home/$newParcelSegment';
  static const String foundItemSegment = 'found-item';
  static const String foundItem = '$home/$foundItemSegment';
  static const String idParam = 'id';
  static const String parcelSegment = 'parcel/:$idParam';
  static const String matchSegment = 'match/:$idParam';
  static const String identitySegment = 'identity';

  static String homeParcel(String id) => '$home/parcel/$id';

  static String parcel(String id) => '$parcels/parcel/$id';

  static String match(String id) => '$lost/match/$id';

  static String identity(String id) => '${match(id)}/$identitySegment';

  static String get verifyIdentity => '$lost/$identitySegment';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffDeskHomeScreen()
            : const DeskHomeScreen();
      case 'parcels':
        return AppEnv.hasBackend
            ? const StaffDeskParcelsScreen()
            : const DeskParcelsScreen();
      case 'lost':
        return AppEnv.hasBackend
            ? const StaffDeskLostScreen()
            : const DeskLostScreen();
      case 'more':
        return const DeskMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'home' => [
          GoRoute(
            path: newParcelSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffDeskNewParcelScreen()
                : const DeskNewParcelScreen(),
          ),
          _parcelRoute(rootNavigatorKey),
          GoRoute(
            path: foundItemSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffDeskFoundItemScreen()
                : const DeskFoundItemScreen(),
          ),
        ],
      'parcels' => [_parcelRoute(rootNavigatorKey)],
      'lost' => [
          GoRoute(
            path: identitySegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const StaffDeskIdentityScreen(),
          ),
          GoRoute(
            path: matchSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final extra = state.extra;
              if (AppEnv.hasBackend && extra is DeskFoundItemRowEntity) {
                return StaffDeskMatchScreen(item: extra);
              }
              return DeskMatchScreen(
                  requestId: state.pathParameters[idParam] ?? '');
            },
            routes: [
              GoRoute(
                path: identitySegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final extra = state.extra;
                  return AppEnv.hasBackend
                      ? StaffDeskIdentityScreen(
                          foundItem:
                              extra is DeskFoundItemRowEntity ? extra : null)
                      : DeskIdentityScreen(
                          requestId: state.pathParameters[idParam] ?? '');
                },
              ),
            ],
          ),
        ],
      _ => const [],
    };
  }

  static GoRoute _parcelRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: parcelSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => switch (state.extra) {
          final DeskParcelRowEntity parcel when AppEnv.hasBackend =>
            StaffDeskParcelScreen(parcel: parcel),
          _ => DeskParcelScreen(parcelId: state.pathParameters[idParam] ?? ''),
        },
      );
}
