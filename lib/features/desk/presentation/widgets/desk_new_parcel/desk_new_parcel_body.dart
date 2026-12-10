import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_selectable_chip_wrap.dart';
import '../../../../../core/widgets/app_selectable_selection_card_list.dart';
import '../../../../../core/widgets/app_text_field.dart';

class DeskNewParcelBody extends StatelessWidget {
  const DeskNewParcelBody({
    super.key,
    required this.initialResident,
    required this.carriers,
    required this.initialCarrierIndex,
    required this.deliveryOptions,
    this.residentController,
    this.onResidentFieldTapped,
    this.onCarrierChanged,
    this.onDeliveryChanged,
  });

  final String initialResident;
  final List<String> carriers;
  final int initialCarrierIndex;
  final List<AppChoiceData> deliveryOptions;

  /// Given by the screen: the field then opens the resident search.
  final TextEditingController? residentController;
  final VoidCallback? onResidentFieldTapped;
  final ValueChanged<int>? onCarrierChanged;
  final ValueChanged<int>? onDeliveryChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  label: LocaleKeys.deskNewParcelResidentOrUnit.tr(),
                  icon: AppIcons.search,
                  controller: residentController,
                  initialValue: initialResident,
                  isReadOnly: onResidentFieldTapped != null,
                  onTap: onResidentFieldTapped,
                ),
                Gap.h16,
                Text(LocaleKeys.deskNewParcelCarrier.tr(),
                    style: AppTextStyles.label.tint(palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: carriers,
                    initialIndex: initialCarrierIndex,
                    isOnCard: true,
                    onSelected: onCarrierChanged),
              ],
            ),
          ),
          Gap.h24,
          Text(LocaleKeys.deskNewParcelHowDelivered.tr(),
              style: AppTextStyles.label.tint(palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
              options: deliveryOptions, onSelected: onDeliveryChanged),
        ],
      ),
    );
  }
}
