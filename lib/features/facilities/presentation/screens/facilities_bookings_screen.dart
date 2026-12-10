import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/facilities_booking_entity.dart';
import '../widgets/facilities_bookings/facilities_bookings_body.dart';

class FacilitiesBookingsScreen extends StatelessWidget {
  const FacilitiesBookingsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonToday.tr(),
        LocaleKeys.facilitiesBookingsTomorrow.tr(),
        LocaleKeys.facilitiesBookingsCancelled.tr(),
      ];

  List<FacilitiesBookingEntity> get _bookings => [
        FacilitiesBookingEntity(
          id: 'pool-mona',
          icon: AppIcons.waves,
          facility: LocaleKeys.facilitiesSamplePool.tr(),
          residentName: LocaleKeys.facilitiesSampleMonaName.tr(),
          unit: LocaleKeys.facilitiesSampleFlat8a.tr(),
          time: formatClock('16:00'),
        ),
        FacilitiesBookingEntity(
          id: 'padel-omar',
          icon: AppIcons.trophy,
          facility: LocaleKeys.facilitiesSamplePadel2.tr(),
          residentName: LocaleKeys.facilitiesSampleOmarName.tr(),
          unit: LocaleKeys.facilitiesSampleVilla27.tr(),
          time: formatClock('18:00'),
        ),
        FacilitiesBookingEntity(
          id: 'gym-karim',
          icon: AppIcons.dumbbell,
          facility: LocaleKeys.facilitiesSampleGym.tr(),
          residentName: LocaleKeys.facilitiesSampleKarimName.tr(),
          unit: LocaleKeys.facilitiesSampleFlat5b.tr(),
          time: formatClock('19:00'),
        ),
        FacilitiesBookingEntity(
          id: 'hall-hala',
          icon: AppIcons.building,
          facility: LocaleKeys.facilitiesSampleClubHall.tr(),
          residentName: LocaleKeys.facilitiesSampleHalaName.tr(),
          unit: LocaleKeys.facilitiesSampleVilla33.tr(),
          time: formatClock('20:30'),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: FacilitiesBookingsBody(filters: _filters, bookings: _bookings),
    );
  }
}
