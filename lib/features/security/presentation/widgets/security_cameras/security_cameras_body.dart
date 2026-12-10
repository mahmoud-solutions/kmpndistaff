import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_dark_notice_row.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../domain/entities/security_camera_entity.dart';
import 'security_cameras_camera_card_widget.dart';

class SecurityCamerasBody extends StatelessWidget {
  const SecurityCamerasBody({
    super.key,
    required this.filters,
    required this.stoppedCameraName,
    required this.stoppedSince,
    required this.cameras,
    this.onOpenPressed,
  });

  final List<String> filters;
  final String stoppedCameraName;
  final String stoppedSince;
  final List<SecurityCameraEntity> cameras;
  final ValueChanged<SecurityCameraEntity>? onOpenPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(labels: filters),
        Gap.h12,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDarkNoticeRow(
                icon: AppIcons.videoOff,
                title: LocaleKeys.securityCamerasStoppedTitle
                    .tr(namedArgs: {'name': stoppedCameraName}),
                line: LocaleKeys.securityCamerasStoppedLine
                    .tr(namedArgs: {'time': formatClock(stoppedSince)}),
              ),
              for (final camera in cameras) ...[
                Gap.h12,
                SecurityCamerasCameraCardWidget(
                  camera: camera,
                  onOpenPressed: onOpenPressed == null
                      ? null
                      : () => onOpenPressed!(camera),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
