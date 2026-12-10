import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_section_header.dart';
import 'design_components_color_swatch_widget.dart';

class DesignComponentsColorsSectionWidget extends StatelessWidget {
  const DesignComponentsColorsSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: LocaleKeys.componentsColors.tr()),
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: const [
            DesignComponentsColorSwatchWidget(
                name: 'Lime', color: AppColors.lime),
            DesignComponentsColorSwatchWidget(
                name: 'Ink', color: AppColors.ink),
            DesignComponentsColorSwatchWidget(
                name: 'Charcoal', color: AppColors.charcoal),
            DesignComponentsColorSwatchWidget(
                name: 'Graphite', color: AppColors.graphite),
            DesignComponentsColorSwatchWidget(
                name: 'Page', color: AppColors.page),
            DesignComponentsColorSwatchWidget(
                name: 'Mist', color: AppColors.mist),
            DesignComponentsColorSwatchWidget(
                name: 'White', color: AppColors.white),
            DesignComponentsColorSwatchWidget(
                name: 'Grey 600', color: AppColors.grey600),
            DesignComponentsColorSwatchWidget(
                name: 'Grey 400', color: AppColors.grey400),
            DesignComponentsColorSwatchWidget(
                name: 'Line', color: AppColors.line),
          ],
        ),
      ],
    );
  }
}
