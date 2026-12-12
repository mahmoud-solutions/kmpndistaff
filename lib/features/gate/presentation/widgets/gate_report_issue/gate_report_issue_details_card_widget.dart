import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_pressable.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class GateReportIssueDetailsCardWidget extends StatelessWidget {
  const GateReportIssueDetailsCardWidget({
    super.key,
    this.onAttachPhotoPressed,
    this.descriptionController,
    this.photos = const [],
    this.maxPhotos = 3,
    this.onRemovePhoto,
  });

  final VoidCallback? onAttachPhotoPressed;
  final TextEditingController? descriptionController;

  /// The attached photos, shown as small squares above the button.
  final List<Uint8List> photos;
  final int maxPhotos;
  final ValueChanged<int>? onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppNoteField(
            label: LocaleKeys.gateReportDescription.tr(),
            hint: LocaleKeys.gateReportDescriptionHint.tr(),
            controller: descriptionController,
            isOnCard: true,
          ),
          if (photos.isNotEmpty) ...[
            Gap.h16,
            Wrap(
              spacing: AppSpace.s8,
              runSpacing: AppSpace.s8,
              children: [
                for (var index = 0; index < photos.length; index++)
                  _PhotoThumb(
                    bytes: photos[index],
                    onRemovePressed: onRemovePhoto == null
                        ? null
                        : () => onRemovePhoto!(index),
                  ),
              ],
            ),
            Gap.h8,
            Text(
              LocaleKeys.gateReportPhotosCount
                  .tr(namedArgs: {'count': '${photos.length}'}),
              style: AppTextStyles.secondary.tint(palette.textSecondary),
            ),
          ],
          if (photos.length < maxPhotos) ...[
            Gap.h16,
            AppSecondaryButton(
              label: photos.isEmpty
                  ? LocaleKeys.gateReportAttachPhoto.tr()
                  : LocaleKeys.gateReportAttachAnother.tr(),
              icon: AppIcons.camera,
              isOnCard: true,
              height: AppSizes.cardButton,
              onPressed: onAttachPhotoPressed ?? () {},
            ),
          ],
        ],
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.bytes, this.onRemovePressed});

  final Uint8List bytes;
  final VoidCallback? onRemovePressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final side = AppSpace.s64 + AppSpace.s8;
    return SizedBox(
      width: side,
      height: side,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: AppRadii.tileAll,
              child: Image.memory(bytes, fit: BoxFit.cover),
            ),
          ),
          if (onRemovePressed != null)
            PositionedDirectional(
              top: AppSpace.s4,
              end: AppSpace.s4,
              child: AppPressable(
                onTap: onRemovePressed,
                semanticLabel: LocaleKeys.gateReportRemovePhoto.tr(),
                builder: (context, pressed) => Container(
                  width: AppSizes.smallRoundButton * 0.75,
                  height: AppSizes.smallRoundButton * 0.75,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: pressed ? palette.pressed : palette.card,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(AppIcons.x,
                      size: AppSizes.icon * 0.7, color: palette.iconPlain),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
