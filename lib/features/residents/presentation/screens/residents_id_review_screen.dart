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
import '../widgets/residents_id_review/residents_id_review_body.dart';

class ResidentsIdReviewScreen extends StatelessWidget {
  const ResidentsIdReviewScreen({super.key, required this.registrationId});

  final String registrationId;

  List<String> get _sides => [
        LocaleKeys.residentsIdReviewFront.tr(),
        LocaleKeys.residentsIdReviewBack.tr()
      ];

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
          icon: AppIcons.user,
          label: LocaleKeys.residentsIdReviewName.tr(),
          value: LocaleKeys.residentsRegistrationMatched.tr(),
        ),
        AppInfoLineData(
          icon: AppIcons.calendar,
          label: LocaleKeys.residentsIdReviewBirthDate.tr(),
          value: LocaleKeys.residentsRegistrationMatched.tr(),
        ),
        AppInfoLineData(
          icon: AppIcons.calendarCheck,
          label: LocaleKeys.residentsIdReviewValidity.tr(),
          value: LocaleKeys.residentsIdReviewValidUntil
              .tr(namedArgs: {'year': ltrIsolate('2029')}),
        ),
        AppInfoLineData(
          icon: AppIcons.idCard,
          label: LocaleKeys.residentsRegistrationNationalId.tr(),
          value: LocaleKeys.residentsRegistrationNotMatched.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow:
          AppBackRow(title: LocaleKeys.residentsRegistrationReviewCard.tr()),
      body: ResidentsIdReviewBody(sides: _sides, facts: _facts),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsIdReviewHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.residentsIdReviewReject.tr(),
          icon: AppIcons.x,
          onPressed: () => context.push(ResidentsRoutes.reject(registrationId)),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsIdReviewActivate.tr(),
          icon: AppIcons.userCheck,
          onPressed: () => context.go(ResidentsRoutes.inbox),
        ),
      ),
    );
  }
}
