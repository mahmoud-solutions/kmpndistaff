import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_memory_photo_viewer_screen.dart';
import '../../../../../../core/widgets/app_pressable.dart';
import '../../../../../../core/widgets/app_secondary_button.dart';

class AnnouncementsNewPhotoWidget extends StatelessWidget {
  const AnnouncementsNewPhotoWidget({
    super.key,
    required this.photoBytes,
    required this.onAddPhotoPressed,
    required this.onDeletePhotoPressed,
  });

  final Uint8List? photoBytes;
  final VoidCallback onAddPhotoPressed;
  final VoidCallback onDeletePhotoPressed;

  @override
  Widget build(BuildContext context) {
    final bytes = photoBytes;
    if (bytes == null) {
      return AppListRowCard(
        icon: AppIcons.camera,
        title: LocaleKeys.announcementsComposeAddPhoto.tr(),
        subtitle: LocaleKeys.announcementsComposeAddPhotoLine.tr(),
        onTap: onAddPhotoPressed,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPressable(
          onTap: () => openMemoryPhotoViewer(context, photoBytes: bytes),
          semanticLabel: LocaleKeys.photoViewerTitle.tr(),
          builder: (context, pressed) => ClipRRect(
            borderRadius: AppRadii.sheetAll,
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.memory(bytes, fit: BoxFit.cover),
            ),
          ),
        ),
        Gap.h8,
        Row(
          children: [
            Expanded(
              child: AppSecondaryButton(
                label: LocaleKeys.announcementsComposeChangePhoto.tr(),
                icon: AppIcons.refreshCw,
                onPressed: onAddPhotoPressed,
              ),
            ),
            Gap.w8,
            Expanded(
              child: AppSecondaryButton(
                label: LocaleKeys.announcementsComposeDeletePhoto.tr(),
                icon: AppIcons.trash2,
                onPressed: onDeletePhotoPressed,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
