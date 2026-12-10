import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_selectable_selection_card_list.dart';
import '../../../../../core/widgets/app_text_field.dart';

class ResidentsIssueCardBody extends StatelessWidget {
  const ResidentsIssueCardBody({
    super.key,
    required this.initialResident,
    required this.types,
    this.residentController,
    this.onResidentTap,
    this.onTypeSelected,
    this.serialController,
  });

  final String initialResident;
  final List<AppChoiceData> types;
  final TextEditingController? residentController;
  final VoidCallback? onResidentTap;
  final ValueChanged<int>? onTypeSelected;
  final TextEditingController? serialController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: LocaleKeys.residentsIssueCardResident.tr(),
                  icon: AppIcons.search,
                  controller: residentController,
                  initialValue:
                      residentController == null ? initialResident : null,
                  isReadOnly: onResidentTap != null,
                  onTap: onResidentTap,
                ),
                if (serialController != null) ...[
                  Gap.h12,
                  AppTextField(
                    label: LocaleKeys.residentsBackendSerialLabel.tr(),
                    icon: AppIcons.creditCard,
                    controller: serialController,
                    isLeftToRight: true,
                  ),
                ],
              ],
            ),
          ),
          Gap.h24,
          Text(LocaleKeys.residentsIssueCardType.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
              options: types, onSelected: onTypeSelected),
        ],
      ),
    );
  }
}
