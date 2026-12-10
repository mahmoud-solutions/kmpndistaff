import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/desk_parcel/desk_parcel_body.dart';

class DeskParcelScreen extends StatelessWidget {
  const DeskParcelScreen({super.key, required this.parcelId});

  final String parcelId;

  @override
  Widget build(BuildContext context) {
    final residentName = LocaleKeys.deskSampleSaraName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.deskParcelTitle.tr()),
      body: DeskParcelBody(
        waitingSince: LocaleKeys.deskParcelWaitingSince
            .tr(namedArgs: {'time': LocaleKeys.deskSampleTwoDaysAgo.tr()}),
        title: LocaleKeys.deskSampleParcelTitle.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.house,
            label: LocaleKeys.deskParcelUnit.tr(),
            value: LocaleKeys.deskSampleFlat4a.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.truck,
            label: LocaleKeys.deskParcelDelivery.tr(),
            value: LocaleKeys.deskParcelDeliveryStaff.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.phoneMissed,
            label: LocaleKeys.deskParcelCall.tr(),
            value: LocaleKeys.deskParcelNoAnswerTwice.tr(),
          ),
        ],
        residentLetter: LocaleKeys.deskSampleSaraLetter.tr(),
        residentName: residentName,
        residentLine: LocaleKeys.deskSampleSaraLine.tr(),
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.deskParcelHint.tr(namedArgs: {'name': residentName}),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskParcelDeliver.tr(),
          icon: AppIcons.packageCheck,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
