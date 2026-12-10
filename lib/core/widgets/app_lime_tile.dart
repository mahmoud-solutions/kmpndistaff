import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../helpers/helper_functions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_ltr_text.dart';
import 'app_pressable.dart';

class AppLimeTile extends StatelessWidget {
  const AppLimeTile(
      {super.key, required this.number, required this.label, this.onTap});

  final String number;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      semanticLabel: '$number $label',
      builder: (context, pressed) => AnimatedOpacity(
        duration: AppConstants.pressAnimation,
        opacity: pressed ? AppConstants.pressedOpacity : 1,
        child: Container(
          height: AppSizes.limeTile,
          padding: EdgeInsets.symmetric(
              horizontal: AppSpace.s16, vertical: AppSpace.s12),
          decoration: BoxDecoration(
              color: AppColors.lime, borderRadius: AppRadii.tileAll),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppLtrText(number, style: AppTextStyles.bigNumber),
                    Text(label,
                        style: AppTextStyles.label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.fade),
                  ],
                ),
              ),
              Container(
                width: AppSizes.smallPill,
                height: AppSizes.smallPill,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: AppColors.ink, shape: BoxShape.circle),
                child: Icon(shortcutArrowIcon(context),
                    size: AppSizes.iconInCircle, color: AppColors.lime),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
