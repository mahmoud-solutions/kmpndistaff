import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_selectable_chip_wrap.dart';
import '../../../../../core/widgets/app_selectable_toggle_row.dart';
import '../../../../../core/widgets/app_text_field.dart';

class PlannerNewTaskBody extends StatelessWidget {
  const PlannerNewTaskBody({
    super.key,
    required this.trades,
    required this.initialTradeIndex,
    required this.initialPlace,
    this.onTradeChanged,
    this.onUrgentChanged,
    this.placeController,
    this.onPlacePressed,
    this.descriptionController,
  });

  final List<String> trades;
  final int initialTradeIndex;
  final String initialPlace;
  final ValueChanged<int>? onTradeChanged;
  final ValueChanged<bool>? onUrgentChanged;
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;
  final TextEditingController? descriptionController;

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
                Text(LocaleKeys.plannerNewTaskTrade.tr(),
                    style: AppTextStyles.label.tint(palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: trades,
                    initialIndex: initialTradeIndex,
                    onSelected: onTradeChanged,
                    isOnCard: true),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.plannerNewTaskPlace.tr(),
                  icon: AppIcons.mapPin,
                  controller: placeController,
                  initialValue: placeController == null ? initialPlace : null,
                  helper: LocaleKeys.plannerNewTaskPlaceHelper.tr(),
                  isReadOnly: onPlacePressed != null,
                  onTap: onPlacePressed,
                ),
              ],
            ),
          ),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppNoteField(
                  label: LocaleKeys.plannerNewTaskDescription.tr(),
                  hint: LocaleKeys.plannerNewTaskDescriptionHint.tr(),
                  controller: descriptionController,
                  isOnCard: true,
                ),
                Gap.h8,
                AppSelectableToggleRow(
                  title: LocaleKeys.plannerNewTaskUrgent.tr(),
                  line: LocaleKeys.plannerNewTaskUrgentLine.tr(),
                  onChanged: onUrgentChanged,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
