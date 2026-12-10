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
import '../residents_routes.dart';
import '../widgets/residents_reject/residents_reject_body.dart';

class ResidentsRejectScreen extends StatelessWidget {
  const ResidentsRejectScreen({super.key, required this.registrationId});

  final String registrationId;

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.imageOff,
          title: LocaleKeys.residentsRejectBlurry.tr(),
          line: LocaleKeys.residentsRejectBlurryLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.calendarX,
          title: LocaleKeys.residentsRejectExpired.tr(),
          line: LocaleKeys.residentsRejectExpiredLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.userX,
          title: LocaleKeys.residentsRejectMismatch.tr(),
          line: LocaleKeys.residentsRejectMismatchLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsRejectTitle.tr()),
      body: ResidentsRejectBody(
          reasons: _reasons,
          initialMessage: LocaleKeys.residentsRejectBlurryMessage.tr()),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsRejectHint.tr(
            namedArgs: {'name': LocaleKeys.residentsSampleYoussefName.tr()}),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsRejectSend.tr(),
          icon: AppIcons.send,
          onPressed: () => context.go(ResidentsRoutes.inbox),
        ),
      ),
    );
  }
}
