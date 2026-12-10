import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/facilities_affected_booking_entity.dart';
import '../facilities_routes.dart';
import '../widgets/facilities_close/facilities_close_body.dart';

class FacilitiesCloseScreen extends StatelessWidget {
  const FacilitiesCloseScreen({super.key, required this.facilityId});

  final String facilityId;

  String get _facilityName => LocaleKeys.facilitiesSampleTennis.tr();

  List<String> get _reasons => [
        LocaleKeys.facilitiesCloseMaintenance.tr(),
        LocaleKeys.facilitiesClosePrivateEvent.tr(),
        LocaleKeys.facilitiesCloseOther.tr(),
      ];

  List<FacilitiesAffectedBookingEntity> get _affected => [
        FacilitiesAffectedBookingEntity(
          letter: LocaleKeys.facilitiesSampleKarimLetter.tr(),
          name: LocaleKeys.facilitiesSampleKarimName.tr(),
          unit: LocaleKeys.facilitiesSampleFlat5b.tr(),
          time: formatClock('09:00'),
        ),
        FacilitiesAffectedBookingEntity(
          letter: LocaleKeys.facilitiesSampleMonaLetter.tr(),
          name: LocaleKeys.facilitiesSampleMonaName.tr(),
          unit: LocaleKeys.facilitiesSampleFlat8a.tr(),
          time: formatClock('11:00'),
        ),
      ];

  Future<void> _confirm(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.lock,
      title: LocaleKeys.facilitiesCloseConfirmTitle.tr(
        namedArgs: {
          'facility': _facilityName,
          'range': formatTimeRange('08:00', '12:00')
        },
      ),
      message: LocaleKeys.facilitiesCloseConfirmLine.tr(),
      confirmLabel: LocaleKeys.facilitiesCloseConfirm.tr(),
      confirmIcon: AppIcons.lock,
      cancelLabel: LocaleKeys.commonBack.tr(),
    );
    if (isConfirmed && context.mounted) context.go(FacilitiesRoutes.list);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.facilitiesCloseTitle.tr()),
      body: FacilitiesCloseBody(
        facilityName: _facilityName,
        reasons: _reasons,
        fromTime: LocaleKeys.facilitiesCloseTomorrowAt
            .tr(namedArgs: {'time': formatClock('08:00')}),
        toTime: LocaleKeys.facilitiesCloseTomorrowAt
            .tr(namedArgs: {'time': formatClock('12:00')}),
        affected: _affected,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.facilitiesCloseHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.facilitiesCloseCloseNamed
              .tr(namedArgs: {'facility': _facilityName}),
          icon: AppIcons.lock,
          onPressed: () => _confirm(context),
        ),
      ),
    );
  }
}
