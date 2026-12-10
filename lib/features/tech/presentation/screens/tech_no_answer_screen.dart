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
import '../widgets/tech_no_answer/tech_no_answer_body.dart';

class TechNoAnswerScreen extends StatelessWidget {
  const TechNoAnswerScreen({super.key, required this.taskId});

  final String taskId;

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
            icon: AppIcons.userX,
            title: LocaleKeys.techNoAnswerNobody.tr(),
            line: LocaleKeys.techNoAnswerNobodyLine.tr()),
        AppChoiceData(
          icon: AppIcons.calendarClock,
          title: LocaleKeys.techNoAnswerPostpone.tr(),
          line: LocaleKeys.techNoAnswerPostponeLine.tr(),
        ),
        AppChoiceData(
            icon: AppIcons.lock,
            title: LocaleKeys.techNoAnswerLocked.tr(),
            line: LocaleKeys.techNoAnswerLockedLine.tr()),
      ];

  @override
  Widget build(BuildContext context) {
    final residentName = LocaleKeys.techSampleOmarName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techNoAnswerTitle.tr()),
      body: TechNoAnswerBody(
        title: LocaleKeys.techNoAnswerCantEnter
            .tr(namedArgs: {'unit': LocaleKeys.techSampleVilla27.tr()}),
        line: LocaleKeys.techNoAnswerCalledLine
            .tr(namedArgs: {'name': residentName}),
        reasons: _reasons,
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.techNoAnswerHint.tr(namedArgs: {'name': residentName}),
        primary: AppPrimaryButton(
          label: LocaleKeys.techNoAnswerLog.tr(),
          icon: AppIcons.calendarCheck,
          onPressed: () => context.go(TechRoutes.tasks),
        ),
      ),
    );
  }
}
