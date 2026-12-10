import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_choice_list.dart';
import '../../../../../core/widgets/app_floating_sheet_frame.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_primary_button.dart';

/// Closing an SOS case: the outcome and a short note (`end_sos`).
class EmergencyEndSosSheetWidget extends StatefulWidget {
  const EmergencyEndSosSheetWidget({super.key, required this.onConfirmed});

  /// The outcome code and the note.
  final void Function(String outcome, String note) onConfirmed;

  @override
  State<EmergencyEndSosSheetWidget> createState() =>
      _EmergencyEndSosSheetWidgetState();
}

class _EmergencyEndSosSheetWidgetState
    extends State<EmergencyEndSosSheetWidget> {
  static const List<String> _outcomes = [
    'handled_on_site',
    'transferred_to_hospital',
    'false_alarm',
  ];

  final TextEditingController _noteController = TextEditingController();
  int _outcomeIndex = 0;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppFloatingSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.emergencyBackendOutcomeTitle.tr(),
              style: AppTextStyles.title.tint(context.palette.text)),
          Gap.h16,
          AppChoiceList(
            choices: [
              AppChoiceData(
                icon: AppIcons.heartPulse,
                title: LocaleKeys.emergencyBackendOutcomeHandled.tr(),
                line: LocaleKeys.emergencyBackendOutcomeHandledLine.tr(),
              ),
              AppChoiceData(
                icon: AppIcons.ambulance,
                title: LocaleKeys.emergencyBackendOutcomeHospital.tr(),
                line: LocaleKeys.emergencyBackendOutcomeHospitalLine.tr(),
              ),
              AppChoiceData(
                icon: AppIcons.circleX,
                title: LocaleKeys.emergencyBackendOutcomeFalseAlarm.tr(),
                line: LocaleKeys.emergencyBackendOutcomeFalseAlarmLine.tr(),
              ),
            ],
            onChanged: (index) => _outcomeIndex = index,
          ),
          Gap.h12,
          AppNoteField(
            label: LocaleKeys.emergencyBackendClosingNote.tr(),
            hint: LocaleKeys.emergencyBackendClosingNoteHint.tr(),
            controller: _noteController,
          ),
          Gap.h16,
          AppPrimaryButton(
            label: LocaleKeys.emergencyBackendEndCase.tr(),
            icon: AppIcons.check,
            onPressed: () => widget.onConfirmed(
                _outcomes[_outcomeIndex], _noteController.text),
          ),
        ],
      ),
    );
  }
}
