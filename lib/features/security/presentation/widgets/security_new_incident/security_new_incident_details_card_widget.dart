import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_photo_thumbs.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_selectable_toggle_row.dart';
import '../../../../../core/widgets/app_text_field.dart';

class SecurityNewIncidentDetailsCardWidget extends StatelessWidget {
  const SecurityNewIncidentDetailsCardWidget({
    super.key,
    required this.initialPlace,
    this.placeController,
    this.onPlacePressed,
    this.detailsController,
    this.onAttachPhotoPressed,
    this.photos = const [],
    this.maxPhotos = 3,
    this.onRemovePhoto,
    this.initialNotify = false,
    this.onNotifyChanged,
  });

  final String initialPlace;
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;
  final TextEditingController? detailsController;
  final VoidCallback? onAttachPhotoPressed;
  final List<Uint8List> photos;
  final int maxPhotos;
  final ValueChanged<int>? onRemovePhoto;
  final bool initialNotify;
  final ValueChanged<bool>? onNotifyChanged;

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
            hint: LocaleKeys.securityNewIncidentPlaceHint.tr(),
            isReadOnly: onPlacePressed != null,
            onTap: onPlacePressed,
          ),
          Gap.h16,
          AppNoteField(
            label: LocaleKeys.securityNewIncidentDetails.tr(),
            hint: LocaleKeys.securityNewIncidentDetailsHint.tr(),
            controller: detailsController,
            isOnCard: true,
          ),
          if (photos.isNotEmpty) ...[
            Gap.h16,
            AppPhotoThumbs(
              photos: photos,
              onRemovePressed: onRemovePhoto,
              removeLabel: LocaleKeys.gateReportRemovePhoto.tr(),
            ),
          ],
          if (photos.length < maxPhotos) ...[
            Gap.h16,
            AppSecondaryButton(
              label: photos.isEmpty
                  ? LocaleKeys.securityNewIncidentAttachPhoto.tr()
                  : LocaleKeys.gateReportAttachAnother.tr(),
              icon: AppIcons.camera,
              isOnCard: true,
              height: AppSizes.cardButton,
              onPressed: onAttachPhotoPressed ?? () {},
            ),
          ],
          Gap.h8,
          AppSelectableToggleRow(
            title: LocaleKeys.securityNewIncidentNotifyManagement.tr(),
            line: LocaleKeys.securityNewIncidentNotifyManagementLine.tr(),
            initialValue: initialNotify,
            onChanged: onNotifyChanged,
          ),
        ],
      ),
    );
  }
}
