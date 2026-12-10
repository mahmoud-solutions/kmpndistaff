import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../desk_routes.dart';
import '../widgets/desk_home/desk_home_body.dart';
import '../../../auth/presentation/staff_compound.dart';

class DeskHomeScreen extends StatelessWidget {
  const DeskHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: DeskHomeBody(
        staffName: StaffCompound.nameOr(
          LocaleKeys.rolesDeskStaff.tr(),
          languageCode: context.locale.languageCode,
        ),
        roleLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.deskHomeRoleTitle.tr(),
            'post': LocaleKeys.rolesDeskPost.tr()
          },
        ),
        waitingParcelsCount: 5,
        storedItemsCount: 3,
        stuckSince: LocaleKeys.deskSampleTwoDaysAgo.tr(),
        stuckTitle: LocaleKeys.deskSampleStuckTitle.tr(),
        stuckLine: LocaleKeys.deskSampleStuckLine.tr(),
        onWaitingParcelsPressed: () => context.go(DeskRoutes.parcels),
        onStoredItemsPressed: () => context.go(DeskRoutes.lost),
        onViewParcelPressed: () =>
            context.push(DeskRoutes.homeParcel('bosta-sara')),
        onReceiveParcelPressed: () => context.push(DeskRoutes.newParcel),
        onFoundSomethingPressed: () => context.push(DeskRoutes.foundItem),
      ),
    );
  }
}
