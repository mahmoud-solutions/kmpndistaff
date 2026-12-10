import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_camera_tile.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';

class SecurityCameraLiveBody extends StatelessWidget {
  const SecurityCameraLiveBody({super.key, required this.keptDays});

  final int keptDays;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCameraTile(
            isLive: true,
            isLarge: true,
            height: AppSizes.cameraLive,
            statusLabel: LocaleKeys.securityCamerasLive.tr(),
            hint: LocaleKeys.securityCamerasLiveHint.tr(),
          ),
          Gap.h12,
          AppCard(
            child: AppInfoList(
              lines: [
                AppInfoLineData(
                  icon: AppIcons.activity,
                  label: LocaleKeys.securityCamerasLastMotion.tr(),
                  value: LocaleKeys.securityCamerasAMinuteAgo.tr(),
                ),
                AppInfoLineData(
                  icon: AppIcons.hardDrive,
                  label: LocaleKeys.securityCamerasRecording.tr(),
                  value: LocaleKeys.securityCamerasKeptDays
                      .tr(namedArgs: {'count': ltrIsolate('$keptDays')}),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
