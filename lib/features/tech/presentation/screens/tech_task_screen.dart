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
import '../../domain/entities/tech_task_stage.dart';
import '../tech_routes.dart';
import '../widgets/tech_task/tech_task_body.dart';
import '../widgets/tech_task/tech_task_start_sheet_widget.dart';

class TechTaskScreen extends StatelessWidget {
  const TechTaskScreen(
      {super.key, required this.taskId, this.stage = TechTaskStage.assigned});

  final String taskId;
  final TechTaskStage stage;

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
            icon: AppIcons.mapPin,
            label: LocaleKeys.techTaskPlace.tr(),
            value: LocaleKeys.techSampleKitchenPlace.tr()),
        AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.techTaskTime.tr(),
            value: formatClock('10:00')),
        AppInfoLineData(
          icon: AppIcons.keyRound,
          label: LocaleKeys.techTaskAbsentResident.tr(),
          value: LocaleKeys.techSampleKeyWithSecurity.tr(),
        ),
      ];

  List<AppChoiceData> _accessOptions(String residentName) => [
        AppChoiceData(
          icon: AppIcons.doorOpen,
          title: LocaleKeys.techTaskResidentOpened.tr(),
          line: LocaleKeys.techTaskResidentHere
              .tr(namedArgs: {'name': residentName}),
        ),
        AppChoiceData(
          icon: AppIcons.keyRound,
          title: LocaleKeys.techTaskKeyFromSecurity.tr(),
          line: LocaleKeys.techTaskKeyLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final residentName = LocaleKeys.techSampleOmarName.tr();
    final isOnTheWay = stage == TechTaskStage.onTheWay;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techTaskTitle.tr()),
      body: TechTaskBody(
        photosLabel: LocaleKeys.techTaskPhotosFromResident.tr(),
        reference: 'SR-0188',
        title: LocaleKeys.techSampleKitchenLeak.tr(),
        description: LocaleKeys.techSampleKitchenLeakDescription.tr(),
        facts: _facts,
        residentLetter: LocaleKeys.techSampleOmarLetter.tr(),
        residentName: residentName,
      ),
      pinned: AppPinnedActions(
        explanation: isOnTheWay
            ? null
            : LocaleKeys.techTaskHint.tr(namedArgs: {'name': residentName}),
        primary: isOnTheWay
            ? AppPrimaryButton(
                label: LocaleKeys.techTaskArrived.tr(),
                icon: AppIcons.mapPin,
                onPressed: () => showAppFloatingSheet<void>(
                  context,
                  builder: (sheetContext) => TechTaskStartSheetWidget(
                    placeName: LocaleKeys.techSampleKitchenPlace.tr(),
                    accessOptions: _accessOptions(residentName),
                    onStartPressed: () {
                      Navigator.pop(sheetContext);
                      context.pushReplacement(TechRoutes.working(taskId));
                    },
                    onResidentAbsentPressed: () {
                      Navigator.pop(sheetContext);
                      context.pushReplacement(TechRoutes.noAnswer(taskId));
                    },
                  ),
                ),
              )
            : AppPrimaryButton(
                label: LocaleKeys.techTaskOnMyWay.tr(),
                icon: AppIcons.navigation,
                onPressed: () => context.pushReplacement(
                    TechRoutes.task(taskId, stage: TechTaskStage.onTheWay)),
              ),
      ),
    );
  }
}
