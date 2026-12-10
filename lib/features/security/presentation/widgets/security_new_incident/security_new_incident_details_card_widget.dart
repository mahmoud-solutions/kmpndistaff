import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_selectable_toggle_row.dart';
import '../../../../../core/widgets/app_text_field.dart';

class SecurityNewIncidentDetailsCardWidget extends StatelessWidget {
  const SecurityNewIncidentDetailsCardWidget({
    super.key,
    required this.initialPlace,
    this.placeController,
    this.detailsController,
    this.onAttachPhotoPressed,
  });

  final String initialPlace;
  final TextEditingController? placeController;
  final TextEditingController? detailsController;
  final VoidCallback? onAttachPhotoPressed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: LocaleKeys.securityNewIncidentPlace.tr(),
            icon: AppIcons.mapPin,
            controller: placeController,
            initialValue: placeController == null ? initialPlace : null,
          ),
          Gap.h16,
          AppNoteField(
            label: LocaleKeys.securityNewIncidentDetails.tr(),
            hint: LocaleKeys.securityNewIncidentDetailsHint.tr(),
            controller: detailsController,
            isOnCard: true,
          ),
          Gap.h16,
          AppSecondaryButton(
            label: LocaleKeys.securityNewIncidentAttachPhoto.tr(),
            icon: AppIcons.camera,
            isOnCard: true,
            height: AppSizes.cardButton,
            onPressed: onAttachPhotoPressed ?? () {},
          ),
          Gap.h8,
          AppSelectableToggleRow(
            title: LocaleKeys.securityNewIncidentNotifyManagement.tr(),
            line: LocaleKeys.securityNewIncidentNotifyManagementLine.tr(),
          ),
        ],
      ),
    );
  }
}
