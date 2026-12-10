import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/facilities_facility_entity.dart';
import '../facilities_routes.dart';
import '../widgets/facilities_list/facilities_list_body.dart';

class FacilitiesListScreen extends StatelessWidget {
  const FacilitiesListScreen({super.key});

  List<FacilitiesFacilityEntity> get _facilities => [
        FacilitiesFacilityEntity(
          id: 'pool',
          icon: AppIcons.waves,
          name: LocaleKeys.facilitiesSamplePool.tr(),
          line: LocaleKeys.facilitiesSamplePoolLine.tr(),
          isOpen: true,
        ),
        FacilitiesFacilityEntity(
          id: 'padel-2',
          icon: AppIcons.trophy,
          name: LocaleKeys.facilitiesSamplePadel2.tr(),
          line: LocaleKeys.facilitiesSamplePadelLine
              .tr(namedArgs: {'time': formatClock('19:00')}),
          isOpen: true,
        ),
        FacilitiesFacilityEntity(
          id: 'gym',
          icon: AppIcons.dumbbell,
          name: LocaleKeys.facilitiesSampleGym.tr(),
          line: LocaleKeys.facilitiesSampleGymLine.tr(),
          isOpen: true,
        ),
        FacilitiesFacilityEntity(
          id: 'club-hall',
          icon: AppIcons.building,
          name: LocaleKeys.facilitiesSampleClubHall.tr(),
          line: LocaleKeys.facilitiesSampleHallLine
              .tr(namedArgs: {'time': formatClock('20:00')}),
          isOpen: false,
        ),
        FacilitiesFacilityEntity(
          id: 'tennis',
          icon: AppIcons.trophy,
          name: LocaleKeys.facilitiesSampleTennis.tr(),
          line: LocaleKeys.facilitiesSampleTennisLine.tr(),
          isOpen: true,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: FacilitiesListBody(
        facilities: _facilities,
        onFacilityPressed: (facility) =>
            context.push(FacilitiesRoutes.facility(facility.id)),
      ),
    );
  }
}
