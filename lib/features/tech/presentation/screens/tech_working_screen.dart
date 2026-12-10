import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../tech_routes.dart';
import '../widgets/tech_working/tech_working_body.dart';
import '../widgets/tech_working/tech_working_part_sheet_widget.dart';

class TechWorkingScreen extends StatelessWidget {
  const TechWorkingScreen({super.key, required this.taskId});

  final String taskId;

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
            icon: AppIcons.mapPin,
            label: LocaleKeys.techTaskPlace.tr(),
            value: LocaleKeys.techSampleKitchenPlace.tr()),
        AppInfoLineData(
          icon: AppIcons.doorOpen,
          label: LocaleKeys.techTaskAccess.tr(),
          value: LocaleKeys.techTaskResidentOpened.tr(),
        ),
      ];

  List<AppChoiceData> _bringOptions(String residentName) => [
        AppChoiceData(
          icon: AppIcons.house,
          title: LocaleKeys.techTaskResidentBrings.tr(),
          line: LocaleKeys.techTaskResidentBringsLine
              .tr(namedArgs: {'name': residentName}),
        ),
        AppChoiceData(
            icon: AppIcons.user,
            title: LocaleKeys.techTaskIBring.tr(),
            line: LocaleKeys.techTaskIBringLine.tr()),
      ];

  @override
  Widget build(BuildContext context) {
    final residentName = LocaleKeys.techSampleOmarName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techTaskTitle.tr()),
      body: TechWorkingBody(
        workingSince: LocaleKeys.techTaskWorkingSince
            .tr(namedArgs: {'time': formatClock('10:04')}),
        title: LocaleKeys.techSampleKitchenLeak.tr(),
        description: LocaleKeys.techSampleKitchenLeakDescription.tr(),
        facts: _facts,
        residentLetter: LocaleKeys.techSampleOmarLetter.tr(),
        residentName: residentName,
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.techTaskWaitingPart.tr(),
          icon: AppIcons.circlePause,
          onPressed: () => showAppFloatingSheet<void>(
            context,
            builder: (sheetContext) => TechWorkingPartSheetWidget(
              initialPart: LocaleKeys.techSampleAngleValve.tr(),
              options: _bringOptions(residentName),
              onPausePressed: () {
                Navigator.pop(sheetContext);
                context.go(TechRoutes.tasks);
              },
              onCancelPressed: () => Navigator.pop(sheetContext),
            ),
          ),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.techTaskFinish.tr(),
          icon: AppIcons.flag,
          onPressed: () => context.push(TechRoutes.done(taskId)),
        ),
      ),
    );
  }
}
