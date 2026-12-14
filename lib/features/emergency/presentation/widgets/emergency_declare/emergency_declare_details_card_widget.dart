import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_selectable_toggle_row.dart';
import '../../../../../core/widgets/app_text_field.dart';

class EmergencyDeclareDetailsCardWidget extends StatelessWidget {
  const EmergencyDeclareDetailsCardWidget(
      {super.key,
      required this.initialPlace,
      required this.initialMessage,
      this.placeController,
      this.onPlacePressed,
      this.messageController,
      this.onStopPassesChanged});

  final String initialPlace;
  final String initialMessage;

  /// Given by the screen when it sends the declaration.
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;
  final TextEditingController? messageController;
  final ValueChanged<bool>? onStopPassesChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
              label: LocaleKeys.emergencyDeclarePlace.tr(),
              icon: AppIcons.mapPin,
              controller: placeController,
              initialValue: initialPlace,
              isReadOnly: onPlacePressed != null,
              onTap: onPlacePressed),
          Gap.h16,
          AppNoteField(
              label: LocaleKeys.emergencyDeclareMessage.tr(),
              controller: messageController,
              initialValue: initialMessage,
              isOnCard: true),
          Gap.h8,
          AppSelectableToggleRow(
            title: LocaleKeys.emergencyDeclareStopPasses.tr(),
            line: LocaleKeys.emergencyDeclareStopPassesLine.tr(),
            initialValue: true,
            onChanged: onStopPassesChanged,
          ),
        ],
      ),
    );
  }
}
