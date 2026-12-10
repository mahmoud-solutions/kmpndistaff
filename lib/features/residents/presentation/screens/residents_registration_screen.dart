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

class ResidentsRegistrationScreen extends StatelessWidget {
  const ResidentsRegistrationScreen({super.key, required this.registrationId});

  final String registrationId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsRegistrationTitle.tr()),
      body: ResidentsProfileBodyWidget(
        letter: LocaleKeys.residentsSampleYoussefLetter.tr(),
        name: LocaleKeys.residentsSampleYoussefName.tr(),
        line: LocaleKeys.residentsRegistrationWantsOwner
            .tr(namedArgs: {'unit': LocaleKeys.residentsSampleVilla31.tr()}),
        facts: [
          AppInfoLineData(
            icon: AppIcons.ticket,
            label: LocaleKeys.residentsRegistrationInviteCode.tr(),
            value: LocaleKeys.residentsRegistrationMatched.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.idCard,
            label: LocaleKeys.residentsRegistrationNationalId.tr(),
            value: LocaleKeys.residentsRegistrationNotMatched.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.users,
            label: LocaleKeys.residentsRegistrationOtherAccount.tr(),
            value: LocaleKeys.residentsRegistrationNone.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.phone,
            label: LocaleKeys.residentsRegistrationPhone.tr(),
            value: formatPhone('01123456789'),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsRegistrationHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.residentsRegistrationRequestInfo.tr(),
          icon: AppIcons.messageCircle,
          onPressed: () {},
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsRegistrationReviewCard.tr(),
          icon: AppIcons.idCard,
          onPressed: () =>
              context.push(ResidentsRoutes.idReview(registrationId)),
        ),
      ),
    );
  }
}
