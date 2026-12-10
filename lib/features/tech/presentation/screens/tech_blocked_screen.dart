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
import '../tech_routes.dart';
import '../widgets/tech_blocked/tech_blocked_body.dart';

class TechBlockedScreen extends StatelessWidget {
  const TechBlockedScreen({super.key, required this.taskId});

  final String taskId;

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.packageX,
          title: LocaleKeys.techBlockedPartMissing.tr(),
          line: LocaleKeys.techBlockedPartMissingLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.users,
          title: LocaleKeys.techBlockedOtherSkill.tr(),
          line: LocaleKeys.techBlockedOtherSkillLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.shieldAlert,
          title: LocaleKeys.techBlockedUnsafe.tr(),
          line: LocaleKeys.techBlockedUnsafeLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techBlockedTitle.tr()),
      body: TechBlockedBody(
          reasons: _reasons, initialPart: LocaleKeys.techSampleAngleValve.tr()),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.techBlockedHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.techBlockedSend.tr(),
          icon: AppIcons.send,
          onPressed: () => context.go(TechRoutes.tasks),
        ),
      ),
    );
  }
}
