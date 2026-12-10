import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/desk_new_parcel/desk_new_parcel_body.dart';

class DeskNewParcelScreen extends StatelessWidget {
  const DeskNewParcelScreen({super.key});

  List<String> get _carriers => [
        LocaleKeys.deskSampleAramex.tr(),
        LocaleKeys.deskSampleBosta.tr(),
        LocaleKeys.deskSampleAmazon.tr(),
        LocaleKeys.deskSampleOther.tr(),
      ];

  List<AppChoiceData> get _deliveryOptions => [
        AppChoiceData(
          icon: AppIcons.truck,
          title: LocaleKeys.deskNewParcelByCourier.tr(),
          line: LocaleKeys.deskNewParcelByCourierLine
              .tr(namedArgs: {'name': LocaleKeys.deskSampleCourierName.tr()}),
        ),
        AppChoiceData(
          icon: AppIcons.store,
          title: LocaleKeys.deskNewParcelPickup.tr(),
          line: LocaleKeys.deskNewParcelPickupLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.bike,
          title: LocaleKeys.deskNewParcelByDriver.tr(),
          line: LocaleKeys.deskNewParcelByDriverLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.deskHomeReceiveParcel.tr()),
      body: DeskNewParcelBody(
        initialResident: LocaleKeys.deskSampleSaraUnit.tr(),
        carriers: _carriers,
        initialCarrierIndex: 1,
        deliveryOptions: _deliveryOptions,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.deskNewParcelHint
            .tr(namedArgs: {'name': LocaleKeys.deskSampleSaraName.tr()}),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskNewParcelSubmit.tr(),
          icon: AppIcons.packageCheck,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
