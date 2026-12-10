import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_scan_viewfinder.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class GateScannerBody extends StatelessWidget {
  const GateScannerBody(
      {super.key,
      this.onCodeScanned,
      this.onLockdownPreview,
      this.onManualEntryPressed,
      this.camera});

  final VoidCallback? onCodeScanned;
  final VoidCallback? onLockdownPreview;
  final VoidCallback? onManualEntryPressed;
  final Widget? camera;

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
            onLongPress: onLockdownPreview,
            child: AppScanViewfinder(
                hint: LocaleKeys.gateScannerHint.tr(), camera: camera),
          ),
          Gap.h24,
          AppSecondaryButton(
            label: LocaleKeys.gateScannerManualEntry.tr(),
            icon: AppIcons.keyboard,
            onPressed: onManualEntryPressed ?? () {},
          ),
        ],
      ),
    );
  }
}
