import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../localization/locale_keys.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_plate_half.dart';

class AppPlateField extends StatelessWidget {
  const AppPlateField({
    super.key,
    this.letters,
    this.digits,
    this.lettersHint,
    this.digitsHint,
    this.lettersController,
    this.digitsController,
  });

  final String? letters;
  final String? digits;
  final String? lettersHint;
  final String? digitsHint;
  final TextEditingController? lettersController;
  final TextEditingController? digitsController;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.tileAll,
        border: Border.all(color: AppColors.ink, width: AppSizes.plateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: AppSizes.plateBand,
            color: AppColors.ink,
            alignment: Alignment.center,
            child: Text(LocaleKeys.commonEgypt.tr(),
                style: AppTextStyles.labelStrong.tint(AppColors.white)),
          ),
          SizedBox(
            height: AppSizes.plateBody,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                children: [
                  Expanded(
                    child: AppPlateHalf(
                      textDirection: TextDirection.rtl,
                      value: letters,
                      hint: lettersHint,
                      controller: lettersController,
                    ),
                  ),
                  Container(width: AppSizes.plateBorder, color: AppColors.ink),
                  Expanded(
                    child: AppPlateHalf(
                      textDirection: TextDirection.ltr,
                      value: digits,
                      hint: digitsHint,
                      controller: digitsController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
