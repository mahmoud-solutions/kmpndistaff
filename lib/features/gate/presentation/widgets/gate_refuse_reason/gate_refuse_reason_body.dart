import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_choice_list.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../gate_shared/gate_person_header_widget.dart';
import 'gate_refuse_reason_note_card_widget.dart';

class GateRefuseReasonBody extends StatelessWidget {
  const GateRefuseReasonBody({
    super.key,
    required this.personLetter,
    required this.personName,
    required this.personLine,
    required this.reasons,
    this.onReasonChanged,
    this.noteController,
  });

  final String personLetter;
  final String personName;
  final String personLine;
  final List<AppChoiceData> reasons;
  final ValueChanged<int>? onReasonChanged;
  final TextEditingController? noteController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
              child: GatePersonHeaderWidget(
                  letter: personLetter, name: personName, line: personLine)),
          AppSectionHeader(title: LocaleKeys.gateRefuseReasonQuestion.tr()),
          AppChoiceList(choices: reasons, onChanged: onReasonChanged),
          Gap.h12,
          GateRefuseReasonNoteCardWidget(controller: noteController),
        ],
      ),
    );
  }
}
