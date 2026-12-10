import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_ltr_text.dart';

class DesignComponentsColorSwatchWidget extends StatelessWidget {
  const DesignComponentsColorSwatchWidget(
      {super.key, required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Container(
          width: AppSpace.s56,
          height: AppSpace.s56,
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppRadii.tileAll,
            border: Border.all(color: palette.outline),
          ),
        ),
        Gap.h4,
        AppLtrText(name,
            style: AppTextStyles.secondary.tint(palette.textSecondary)),
      ],
    );
  }
}
