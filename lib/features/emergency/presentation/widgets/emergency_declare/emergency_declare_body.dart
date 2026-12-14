import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_choice_list.dart';
import 'emergency_declare_details_card_widget.dart';

class EmergencyDeclareBody extends StatelessWidget {
  const EmergencyDeclareBody({
    super.key,
    required this.types,
    required this.initialPlace,
    required this.initialMessage,
    this.onTypeChanged,
    this.placeController,
    this.onPlacePressed,
    this.messageController,
    this.onStopPassesChanged,
  });

  final List<AppChoiceData> types;
  final String initialPlace;
  final String initialMessage;
  final ValueChanged<int>? onTypeChanged;
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;
  final TextEditingController? messageController;
  final ValueChanged<bool>? onStopPassesChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.emergencyDeclareType.tr(),
              style: AppTextStyles.section.tint(context.palette.text)),
          Gap.h12,
          AppChoiceList(choices: types, onChanged: onTypeChanged),
          Gap.h12,
          EmergencyDeclareDetailsCardWidget(
              initialPlace: initialPlace,
              initialMessage: initialMessage,
              placeController: placeController,
              onPlacePressed: onPlacePressed,
              messageController: messageController,
              onStopPassesChanged: onStopPassesChanged),
        ],
      ),
    );
  }
}
