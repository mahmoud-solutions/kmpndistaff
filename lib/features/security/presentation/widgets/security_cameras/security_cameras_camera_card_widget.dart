import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_camera_tile.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';
import '../../../domain/entities/security_camera_entity.dart';

class SecurityCamerasCameraCardWidget extends StatelessWidget {
  const SecurityCamerasCameraCardWidget(
      {super.key, required this.camera, this.onOpenPressed});

  final SecurityCameraEntity camera;
  final VoidCallback? onOpenPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCameraTile(
            isLive: camera.isLive,
            statusLabel: camera.isLive
                ? LocaleKeys.securityCamerasLive.tr()
                : LocaleKeys.securityCamerasStopped.tr(),
          ),
          Gap.h12,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(camera.name,
                        style: AppTextStyles.rowTitle.tint(palette.text)),
                    Text(camera.state,
                        style: AppTextStyles.secondary
                            .tint(palette.textSecondary)),
                  ],
                ),
              ),
              Gap.w12,
              AppSmallPillButton(
                  label: LocaleKeys.securityCamerasOpen.tr(),
                  onPressed: onOpenPressed ?? () {}),
            ],
          ),
        ],
      ),
    );
  }
}
