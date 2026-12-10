import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/facilities_scan_status.dart';
import '../facilities_routes.dart';
import '../widgets/facilities_today/facilities_today_body.dart';

class FacilitiesTodayScreen extends StatelessWidget {
  const FacilitiesTodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: FacilitiesTodayBody(
        staffName: LocaleKeys.rolesFacilitiesStaff.tr(),
        roleLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.facilitiesTodayRoleTitle.tr(),
            'post': LocaleKeys.rolesFacilitiesPost.tr()
          },
        ),
        todayBookingsCount: 18,
        inPoolCount: 12,
        startsIn: LocaleKeys.facilitiesSampleInTenMinutes.tr(),
        nextTitle: LocaleKeys.facilitiesSampleAtTime.tr(
          namedArgs: {
            'place': LocaleKeys.facilitiesSamplePadel2.tr(),
            'time': formatClock('18:00')
          },
        ),
        nextLine: LocaleKeys.facilitiesSampleOmarWithGuest.tr(),
        onTodayBookingsPressed: () => context.go(FacilitiesRoutes.bookings),
        onInPoolPressed: () => context.push(FacilitiesRoutes.todayCounter),
        onCheckInPressed: () =>
            context.push(FacilitiesRoutes.result(FacilitiesScanStatus.valid)),
        onScanPressed: () => context.push(FacilitiesRoutes.scanner),
      ),
    );
  }
}
