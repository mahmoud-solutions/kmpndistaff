import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_index_scope.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../tech_routes.dart';
import '../widgets/tech_done/tech_done_body.dart';

class TechDoneScreen extends StatelessWidget {
  const TechDoneScreen({super.key, required this.taskId});

  final String taskId;

  List<AppChoiceData> get _outcomes => [
        AppChoiceData(
            icon: AppIcons.circleCheck,
            title: LocaleKeys.techDoneSolved.tr(),
            line: LocaleKeys.techDoneSolvedLine.tr()),
        AppChoiceData(
            icon: AppIcons.circleX,
            title: LocaleKeys.techDoneNotSolved.tr(),
            line: LocaleKeys.techDoneNotSolvedLine.tr()),
      ];

  @override
  Widget build(BuildContext context) {
    return AppIndexScope(
      builder: (context, selectedIndex, onSelected) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.techDoneTitle.tr()),
        body: TechDoneBody(outcomes: _outcomes, onOutcomeChanged: onSelected),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.techDoneHint.tr(),
          primary: AppPrimaryButton(
            label: LocaleKeys.techDoneTitle.tr(),
            icon: AppIcons.check,
            onPressed: () => selectedIndex == 0
                ? context.go(TechRoutes.tasks)
                : context.pushReplacement(TechRoutes.blocked(taskId)),
          ),
        ),
      ),
    );
  }
}
