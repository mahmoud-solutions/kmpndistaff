import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_scan_frame_painter.dart';

class AppScanViewfinder extends StatelessWidget {
  const AppScanViewfinder(
      {super.key,
      required this.hint,
      this.isDisabled = false,
      this.height,
      this.cornerAction,
      this.camera});

  final String hint;
  final bool isDisabled;
  final double? height;
  final Widget? cornerAction;

  /// A live camera preview drawn under the frame, when the screen has one.
  final Widget? camera;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height ?? AppSizes.viewfinder,
      decoration: BoxDecoration(
          color: AppColors.charcoal, borderRadius: AppRadii.sheetAll),
      child: Stack(
        children: [
          if (camera != null)
            Positioned.fill(
              child: ClipRRect(borderRadius: AppRadii.sheetAll, child: camera!),
            ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: AppSizes.scanFrame,
                  child: CustomPaint(
                      painter: AppScanFramePainter(
                          color:
                              isDisabled ? AppColors.grey400 : AppColors.lime)),
                ),
                Gap.h24,
                Text(hint,
                    style: AppTextStyles.bodyMedium.tint(AppColors.white),
                    textAlign: TextAlign.center),
              ],
            ),
          ),
          if (cornerAction != null)
            PositionedDirectional(
                top: AppSpace.s16, end: AppSpace.s16, child: cornerAction!),
        ],
      ),
    );
  }
}
