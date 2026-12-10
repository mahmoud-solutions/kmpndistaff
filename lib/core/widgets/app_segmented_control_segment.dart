import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppSegmentedControlSegment extends StatelessWidget {
  const AppSegmentedControlSegment(
      {super.key, required this.label, required this.isSelected, this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.stateAnimation,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: isSelected ? palette.selected : null,
            borderRadius: AppRadii.pillAll),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: isSelected
              ? AppTextStyles.labelStrong.tint(palette.selectedText)
              : AppTextStyles.label.tint(palette.text),
        ),
      ),
    );
  }
}
