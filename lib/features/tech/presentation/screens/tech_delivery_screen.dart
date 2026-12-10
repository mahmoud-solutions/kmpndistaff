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
import '../tech_routes.dart';
import '../widgets/tech_delivery/tech_delivery_body.dart';

class TechDeliveryScreen extends StatelessWidget {
  const TechDeliveryScreen({super.key, required this.taskId});

  final String taskId;

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
            icon: AppIcons.inbox,
            label: LocaleKeys.techDeliveryFrom.tr(),
            value: LocaleKeys.techSampleFrontDesk.tr()),
        AppInfoLineData(
            icon: AppIcons.house,
            label: LocaleKeys.techDeliveryTo.tr(),
            value: LocaleKeys.techSampleVilla27Door.tr()),
        AppInfoLineData(
            icon: AppIcons.footprints,
            label: LocaleKeys.techDeliveryDistance.tr(),
            value: LocaleKeys.techSampleWalk6.tr()),
      ];

  @override
  Widget build(BuildContext context) {
    final residentName = LocaleKeys.techSampleOmarName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techDeliveryTitle.tr()),
      body: TechDeliveryBody(
        title: LocaleKeys.techDeliveryParcelFor
            .tr(namedArgs: {'name': residentName}),
        line: LocaleKeys.techSampleMediumBox.tr(),
        facts: _facts,
        residentLetter: LocaleKeys.techSampleOmarLetter.tr(),
        residentName: residentName,
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.techDeliveryHint.tr(namedArgs: {'name': residentName}),
        primary: AppPrimaryButton(
          label: LocaleKeys.techDeliveryPickedUp.tr(),
          icon: AppIcons.packageCheck,
          onPressed: () => context.go(TechRoutes.tasks),
        ),
      ),
    );
  }
}
