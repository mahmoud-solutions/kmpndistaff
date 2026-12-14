import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_selectable_chip_wrap.dart';
import '../../../../../core/widgets/app_selectable_toggle_row.dart';
import '../../../../../core/widgets/app_text_field.dart';

class TechFaultBody extends StatelessWidget {
  const TechFaultBody(
      {super.key,
      required this.types,
      required this.initialPlace,
      this.onAddPhotoPressed,
      this.onTypeChanged,
      this.placeController,
    this.onPlacePressed,
      this.descriptionController,
      this.onUrgentChanged,
      this.photoAttached = false});

  final List<String> types;
  final String initialPlace;
  final VoidCallback? onAddPhotoPressed;
  final ValueChanged<int>? onTypeChanged;
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;
  final TextEditingController? descriptionController;
  final ValueChanged<bool>? onUrgentChanged;
  final bool photoAttached;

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
                Text(LocaleKeys.techFaultType.tr(),
                    style: AppTextStyles.label.tint(palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: types, isOnCard: true, onSelected: onTypeChanged),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.techFaultPlace.tr(),
                  icon: AppIcons.mapPin,
                  controller: placeController,
                  initialValue: initialPlace,
                  helper: LocaleKeys.techFaultPlaceHelper.tr(),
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
                  label: LocaleKeys.techFaultWhatSeen.tr(),
                  hint: LocaleKeys.techFaultWhatSeenHint.tr(),
                  controller: descriptionController,
                  isOnCard: true,
                ),
                Gap.h8,
                AppSelectableToggleRow(
                    title: LocaleKeys.techFaultUrgent.tr(),
                    line: LocaleKeys.techFaultUrgentLine.tr(),
                    onChanged: onUrgentChanged),
              ],
            ),
          ),
          Gap.h12,
          AppListRowCard(
            icon: photoAttached ? AppIcons.circleCheck : AppIcons.camera,
            title: LocaleKeys.techFaultAddPhoto.tr(),
            subtitle: photoAttached
                ? LocaleKeys.techBackendPhotoAttached.tr()
                : LocaleKeys.techFaultOptional.tr(),
            onTap: onAddPhotoPressed,
          ),
        ],
      ),
    );
  }
}
