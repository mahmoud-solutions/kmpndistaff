import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../facilities_routes.dart';
import '../widgets/facilities_facility/facilities_facility_body.dart';

class FacilitiesFacilityScreen extends StatelessWidget {
  const FacilitiesFacilityScreen({super.key, required this.facilityId});

  final String facilityId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.facilitiesSamplePool.tr()),
      body: FacilitiesFacilityBody(
        isOpen: true,
        peopleInside: LocaleKeys.facilitiesFacilityPeopleInside
            .tr(namedArgs: {'count': '12'}),
        capacity: LocaleKeys.facilitiesFacilityCapacity
            .tr(namedArgs: {'count': '40'}),
        facts: [
          AppInfoLineData(
            icon: AppIcons.calendarClock,
            label: LocaleKeys.facilitiesFacilityNextBooking.tr(),
            value: LocaleKeys.facilitiesSampleNextBookingValue.tr(
              namedArgs: {
                'time': formatClock('18:30'),
                'name': LocaleKeys.facilitiesSampleMonaName.tr()
              },
            ),
          ),
          AppInfoLineData(
            icon: AppIcons.lifeBuoy,
            label: LocaleKeys.facilitiesFacilityLifeguard.tr(),
            value: LocaleKeys.facilitiesSampleLifeguardName.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.sparkles,
            label: LocaleKeys.facilitiesFacilityLastCleaned.tr(),
            value: LocaleKeys.facilitiesResultTodayRange
                .tr(namedArgs: {'range': formatClock('07:00')}),
          ),
        ],
        onSummaryPressed: () =>
            context.push(FacilitiesRoutes.facilityCounter(facilityId)),
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.facilitiesFacilityClose.tr(),
          icon: AppIcons.lock,
          onPressed: () => context.push(FacilitiesRoutes.close(facilityId)),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.facilitiesScannerTitle.tr(),
          icon: AppIcons.scanLine,
          onPressed: () =>
              context.push(FacilitiesRoutes.facilityScanner(facilityId)),
        ),
      ),
    );
  }
}
