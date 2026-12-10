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
import '../widgets/residents_suspend/residents_suspend_body.dart';

class ResidentsSuspendScreen extends StatelessWidget {
  const ResidentsSuspendScreen({super.key, required this.unitId});

  final String unitId;

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.paintRoller,
          title: LocaleKeys.residentsSuspendFinishing.tr(),
          line: LocaleKeys.residentsSuspendFinishingLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.scale,
          title: LocaleKeys.residentsSuspendDispute.tr(),
          line: LocaleKeys.residentsSuspendDisputeLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.building2,
          title: LocaleKeys.residentsSuspendUnsold.tr(),
          line: LocaleKeys.residentsSuspendUnsoldLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsUnitSuspend.tr()),
      body: ResidentsSuspendBody(
        unitName: LocaleKeys.residentsSampleFlat9d.tr(),
        unitLine: LocaleKeys.residentsSampleFlat9dLineOwner.tr(),
        reasons: _reasons,
        fromDate: LocaleKeys.commonToday.tr(),
        toDate: LocaleKeys.residentsSampleNov30.tr(),
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsSuspendHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsUnitSuspend.tr(),
          icon: AppIcons.circlePause,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
