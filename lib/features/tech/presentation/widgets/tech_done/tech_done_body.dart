import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_choice_list.dart';
import '../../../../../core/widgets/app_note_field.dart';

class TechDoneBody extends StatelessWidget {
  const TechDoneBody(
      {super.key,
      required this.outcomes,
      this.onOutcomeChanged,
      this.noteController});

  final List<AppChoiceData> outcomes;
  final ValueChanged<int>? onOutcomeChanged;
  final TextEditingController? noteController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppChoiceList(choices: outcomes, onChanged: onOutcomeChanged),
          Gap.h12,
          AppCard(
            child: AppNoteField(
              label: LocaleKeys.techDoneNote.tr(),
              hint: LocaleKeys.techDoneNoteHint.tr(),
              controller: noteController,
              isOnCard: true,
            ),
          ),
        ],
      ),
    );
  }
}
