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
import '../desk_routes.dart';
import '../widgets/desk_identity/desk_identity_body.dart';

class DeskIdentityScreen extends StatelessWidget {
  const DeskIdentityScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.deskMatchCheckId.tr()),
      body: DeskIdentityBody(
        letter: LocaleKeys.deskSampleHalaLetter.tr(),
        name: LocaleKeys.deskSampleHalaName.tr(),
        line: LocaleKeys.deskSampleHalaLine.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.idCard,
            label: LocaleKeys.deskIdentityNationalId.tr(),
            value: LocaleKeys.deskIdentityEndsWith
                .tr(namedArgs: {'digits': ltrIsolate('4417')}),
          ),
          AppInfoLineData(
            icon: AppIcons.calendar,
            label: LocaleKeys.deskIdentityBirthYear.tr(),
            value: ltrIsolate('1988'),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.deskIdentityHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.deskIdentityNoMatch.tr(),
          icon: AppIcons.x,
          onPressed: () => context.pop(),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskIdentityHandOver.tr(),
          icon: AppIcons.check,
          onPressed: () => context.go(DeskRoutes.lost),
        ),
      ),
    );
  }
}
