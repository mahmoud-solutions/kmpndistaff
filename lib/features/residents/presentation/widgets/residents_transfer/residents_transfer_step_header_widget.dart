import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';

class ResidentsTransferStepHeaderWidget extends StatelessWidget {
  const ResidentsTransferStepHeaderWidget(
      {super.key, required this.step, required this.title});

  final String step;
  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(step, style: AppTextStyles.label.tint(palette.textSecondary)),
        Gap.h4,
        Text(title, style: AppTextStyles.section.tint(palette.text)),
      ],
    );
  }
}
