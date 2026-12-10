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
import '../residents_routes.dart';
import '../widgets/residents_shared/residents_profile_body_widget.dart';

class ResidentsResidentScreen extends StatelessWidget {
  const ResidentsResidentScreen({super.key, required this.residentId});

  final String residentId;

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
          icon: AppIcons.users,
          label: LocaleKeys.residentsResidentFamily.tr(),
          value: LocaleKeys.residentsSampleFourMembers.tr(),
        ),
        AppInfoLineData(
          icon: AppIcons.car,
          label: LocaleKeys.residentsResidentCars.tr(),
          value: LocaleKeys.residentsSampleTwoCars.tr(),
        ),
        AppInfoLineData(
          icon: AppIcons.ticket,
          label: LocaleKeys.residentsResidentPasses.tr(),
          value: LocaleKeys.residentsSampleThreePasses.tr(),
        ),
        AppInfoLineData(
          icon: AppIcons.phone,
          label: LocaleKeys.residentsRegistrationPhone.tr(),
          value: formatPhone('01012345627'),
        ),
        AppInfoLineData(
          icon: AppIcons.wallet,
          label: LocaleKeys.residentsResidentDues.tr(),
          value: LocaleKeys.residentsRegistrationNone.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsResidentTitle.tr()),
      body: ResidentsProfileBodyWidget(
        letter: LocaleKeys.residentsSampleOmarLetter.tr(),
        name: LocaleKeys.residentsSampleOmarName.tr(),
        line: LocaleKeys.residentsSampleOmarLine.tr(),
        facts: _facts,
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.residentsResidentRestrict.tr(),
          icon: AppIcons.circlePause,
          onPressed: () => context.push(ResidentsRoutes.restrict(residentId)),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsResidentEditPermissions.tr(),
          icon: AppIcons.shield,
          onPressed: () =>
              context.push(ResidentsRoutes.permissions(residentId)),
        ),
      ),
    );
  }
}
