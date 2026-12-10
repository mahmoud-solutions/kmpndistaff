import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppLegendChip extends StatelessWidget {
  const AppLegendChip({super.key, required this.marker, required this.label});

  final Widget marker;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: AppSizes.statusChip,
      padding: EdgeInsets.symmetric(horizontal: AppSpace.s12),
      decoration: BoxDecoration(
          borderRadius: AppRadii.pillAll,
          border: Border.all(color: palette.outline)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          marker,
          Gap.w8,
          Text(label, style: AppTextStyles.label.tint(palette.text)),
        ],
      ),
    );
  }
}
