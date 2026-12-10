import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppInkChip extends StatelessWidget {
  const AppInkChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: AppSizes.statusChip,
      padding: EdgeInsets.symmetric(horizontal: AppSpace.s12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: palette.selected, borderRadius: AppRadii.pillAll),
      child: Text(label,
          maxLines: 1,
          softWrap: false,
          style: AppTextStyles.labelStrong.tint(palette.selectedText)),
    );
  }
}
