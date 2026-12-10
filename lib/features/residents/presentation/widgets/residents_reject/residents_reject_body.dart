import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_selectable_selection_card_list.dart';

class ResidentsRejectBody extends StatelessWidget {
  const ResidentsRejectBody(
      {super.key,
      required this.reasons,
      required this.initialMessage,
      this.onReasonChanged,
      this.messageController});

  final List<AppChoiceData> reasons;
  final String initialMessage;
  final ValueChanged<int>? onReasonChanged;
  final TextEditingController? messageController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSelectableSelectionCardList(
              options: reasons, onSelected: onReasonChanged),
          Gap.h12,
          AppCard(
            child: AppNoteField(
              label: LocaleKeys.residentsRejectMessage.tr(),
              controller: messageController,
              initialValue: initialMessage,
              isOnCard: true,
            ),
          ),
        ],
      ),
    );
  }
}
