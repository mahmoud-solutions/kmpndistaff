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
import '../widgets/residents_restrict/residents_restrict_body.dart';

class ResidentsRestrictScreen extends StatelessWidget {
  const ResidentsRestrictScreen({super.key, required this.residentId});

  final String residentId;

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.wallet,
          title: LocaleKeys.residentsRestrictUnpaid.tr(),
          line: LocaleKeys.residentsRestrictUnpaidLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.triangleAlert,
          title: LocaleKeys.residentsRestrictViolation.tr(),
          line: LocaleKeys.residentsRestrictViolationLine.tr(),
        ),
      ];

  List<String> get _services => [
        LocaleKeys.residentsRestrictVisitorPasses.tr(),
        LocaleKeys.residentsRestrictFacilityBooking.tr(),
        LocaleKeys.residentsRestrictAddFamily.tr(),
        LocaleKeys.residentsRestrictRegisterCars.tr(),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsResidentRestrict.tr()),
      body: ResidentsRestrictBody(
        letter: LocaleKeys.residentsSampleOmarLetter.tr(),
        name: LocaleKeys.residentsSampleOmarName.tr(),
        line: LocaleKeys.residentsSampleOmarLine.tr(),
        reasons: _reasons,
        services: _services,
        initialServices: const {0, 1},
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsRestrictHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsResidentRestrict.tr(),
          icon: AppIcons.circlePause,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
