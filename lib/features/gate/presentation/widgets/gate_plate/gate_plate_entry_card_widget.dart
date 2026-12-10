import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_plate_field.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class GatePlateEntryCardWidget extends StatelessWidget {
  const GatePlateEntryCardWidget({
    super.key,
    required this.lettersController,
    required this.digitsController,
    this.onCameraPressed,
  });

  final TextEditingController lettersController;
  final TextEditingController digitsController;
  final VoidCallback? onCameraPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.gatePlateLabel.tr(),
              style: AppTextStyles.label.tint(palette.textSecondary)),
          Gap.h8,
          AppPlateField(
            lettersController: lettersController,
            digitsController: digitsController,
            lettersHint: LocaleKeys.gateSamplePlateLettersA.tr(),
            digitsHint: '4821',
          ),
          Gap.h8,
          Text(LocaleKeys.gatePlateHelper.tr(),
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
          Gap.h16,
          AppSecondaryButton(
            label: LocaleKeys.gatePlateCamera.tr(),
            icon: AppIcons.camera,
            isOnCard: true,
            height: AppSizes.cardButton,
            onPressed: onCameraPressed ?? () {},
          ),
        ],
      ),
    );
  }
}
