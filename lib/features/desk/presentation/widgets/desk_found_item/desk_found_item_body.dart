import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_selectable_chip_wrap.dart';
import '../../../../../core/widgets/app_text_field.dart';

class DeskFoundItemBody extends StatelessWidget {
  const DeskFoundItemBody({
    super.key,
    required this.kinds,
    required this.initialKindIndex,
    required this.initialDescription,
    required this.initialPlace,
    required this.storagePlaces,
    required this.initialStorageIndex,
    this.onAddPhotoPressed,
    this.onKindChanged,
    this.onStorageChanged,
    this.descriptionController,
    this.placeController,
    this.onPlacePressed,
  });

  final List<String> kinds;
  final int initialKindIndex;
  final String initialDescription;
  final String initialPlace;
  final List<String> storagePlaces;
  final int initialStorageIndex;
  final VoidCallback? onAddPhotoPressed;
  final ValueChanged<int>? onKindChanged;
  final ValueChanged<int>? onStorageChanged;

  /// With a controller the field starts from it, not from the initial text.
  final TextEditingController? descriptionController;
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;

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
                Text(LocaleKeys.deskFoundItemWhatIsIt.tr(),
                    style: AppTextStyles.label.tint(palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: kinds,
                    initialIndex: initialKindIndex,
                    onSelected: onKindChanged,
                    isOnCard: true),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.deskFoundItemDescription.tr(),
                  icon: AppIcons.pencil,
                  controller: descriptionController,
                  initialValue:
                      descriptionController == null ? initialDescription : null,
                ),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.deskFoundItemWhereFound.tr(),
                  icon: AppIcons.mapPin,
                  controller: placeController,
                  initialValue: placeController == null ? initialPlace : null,
                  isReadOnly: onPlacePressed != null,
                  onTap: onPlacePressed,
                ),
              ],
            ),
          ),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(LocaleKeys.deskFoundItemWhereKept.tr(),
                    style: AppTextStyles.label.tint(palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: storagePlaces,
                    initialIndex: initialStorageIndex,
                    onSelected: onStorageChanged,
                    isOnCard: true),
              ],
            ),
          ),
          Gap.h12,
          AppListRowCard(
            icon: AppIcons.camera,
            title: LocaleKeys.deskFoundItemAddPhoto.tr(),
            subtitle: LocaleKeys.deskFoundItemAddPhotoLine.tr(),
            onTap: onAddPhotoPressed,
          ),
        ],
      ),
    );
  }
}
