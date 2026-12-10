import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_choice_list.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_text_field.dart';

class TechBlockedBody extends StatelessWidget {
  const TechBlockedBody(
      {super.key,
      required this.reasons,
      required this.initialPart,
      this.onReasonChanged,
      this.partController,
      this.noteController});

  final List<AppChoiceData> reasons;
  final String initialPart;
  final ValueChanged<int>? onReasonChanged;
  final TextEditingController? partController;
  final TextEditingController? noteController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppChoiceList(choices: reasons, onChanged: onReasonChanged),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: LocaleKeys.techBlockedPartLabel.tr(),
                  icon: AppIcons.search,
                  controller: partController,
                  initialValue: initialPart,
                  helper: LocaleKeys.techBlockedPartHelper.tr(),
                ),
                Gap.h16,
                AppNoteField(
                  label: LocaleKeys.techBlockedNote.tr(),
                  hint: LocaleKeys.techBlockedNoteHint.tr(),
                  controller: noteController,
                  isOnCard: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
