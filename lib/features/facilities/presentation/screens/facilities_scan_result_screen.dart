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
import '../../domain/entities/facilities_scan_status.dart';
import '../facilities_routes.dart';
import '../widgets/facilities_scan_result/facilities_scan_result_body.dart';

class FacilitiesScanResultScreen extends StatelessWidget {
  const FacilitiesScanResultScreen({super.key, required this.status});

  final FacilitiesScanStatus status;

  bool get _isValid => status == FacilitiesScanStatus.valid;

  String get _residentName => LocaleKeys.facilitiesSampleOmarName.tr();

  List<AppInfoLineData> get _facts => _isValid
      ? [
          AppInfoLineData(
            icon: AppIcons.user,
            label: LocaleKeys.facilitiesResultResident.tr(),
            value: LocaleKeys.facilitiesBookingsLine.tr(
              namedArgs: {
                'resident': _residentName,
                'unit': LocaleKeys.facilitiesSampleVilla27.tr()
              },
            ),
          ),
          AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.facilitiesResultTime.tr(),
            value: formatTimeRange('18:00', '19:00'),
          ),
          AppInfoLineData(
            icon: AppIcons.users,
            label: LocaleKeys.facilitiesResultGuests.tr(),
            value: LocaleKeys.facilitiesResultOneGuest.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.creditCard,
            label: LocaleKeys.facilitiesResultPayment.tr(),
            value: LocaleKeys.facilitiesResultPaidOnline.tr(),
          ),
        ]
      : [
          AppInfoLineData(
            icon: AppIcons.building2,
            label: LocaleKeys.facilitiesResultFacility.tr(),
            value: LocaleKeys.facilitiesSamplePadel2.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.calendar,
            label: LocaleKeys.facilitiesResultSlot.tr(),
            value: LocaleKeys.facilitiesResultTodayRange
                .tr(namedArgs: {'range': formatTimeRange('20:00', '21:00')}),
          ),
        ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.facilitiesResultTitle.tr()),
      body: FacilitiesScanResultBody(
        isValid: _isValid,
        title: _isValid
            ? LocaleKeys.facilitiesResultValid.tr()
            : LocaleKeys.facilitiesResultWrongTime.tr(),
        line: _isValid
            ? LocaleKeys.facilitiesSamplePadel2.tr()
            : LocaleKeys.facilitiesResultWrongTimeLine.tr(namedArgs: {
                'name': _residentName,
                'time': formatClock('20:00')
              }),
        facts: _facts,
        note: _isValid ? null : LocaleKeys.facilitiesResultBookingOnly.tr(),
      ),
      pinned: _isValid
          ? AppPinnedActions(
              explanation: LocaleKeys.facilitiesResultValidHint
                  .tr(namedArgs: {'name': _residentName}),
              primary: AppPrimaryButton(
                label: LocaleKeys.facilitiesTodayCheckIn.tr(),
                icon: AppIcons.logIn,
                onPressed: () => context.go(FacilitiesRoutes.today),
              ),
            )
          : AppPinnedActions(
              primary: AppPrimaryButton(
                label: LocaleKeys.facilitiesResultScanAnother.tr(),
                icon: AppIcons.scanLine,
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(FacilitiesRoutes.scanner),
              ),
            ),
    );
  }
}
