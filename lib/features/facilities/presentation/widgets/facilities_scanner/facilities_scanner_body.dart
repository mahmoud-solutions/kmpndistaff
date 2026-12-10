import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_flashlight_button.dart';
import '../../../../../core/widgets/app_scan_viewfinder.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class FacilitiesScannerBody extends StatelessWidget {
  const FacilitiesScannerBody(
      {super.key,
      this.onCodeScanned,
      this.onWrongTimePreview,
      this.onSearchPressed});

  final VoidCallback? onCodeScanned;
  final VoidCallback? onWrongTimePreview;
  final VoidCallback? onSearchPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onCodeScanned,
            onLongPress: onWrongTimePreview,
            child: AppScanViewfinder(
              hint: LocaleKeys.facilitiesScannerHint.tr(),
              height: AppSizes.viewfinderCompact,
              cornerAction: const AppFlashlightButton(),
            ),
          ),
          Gap.h24,
          AppSecondaryButton(
            label: LocaleKeys.facilitiesScannerSearchByName.tr(),
            icon: AppIcons.search,
            onPressed: onSearchPressed,
          ),
        ],
      ),
    );
  }
}
