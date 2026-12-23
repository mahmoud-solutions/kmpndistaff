import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import 'app_segmented_control_segment.dart';

class AppSegmentedControl extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    this.onSelected,
    this.isOnCard = false,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int>? onSelected;
  final bool isOnCard;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: AppSizes.segmented,
      padding: EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
          border: context.palette.cardBorder, //
          color: isOnCard ? palette.chipOnCard : palette.chip,
          borderRadius: AppRadii.pillAll),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: AppSegmentedControlSegment(
                label: labels[i],
                isSelected: i == selectedIndex,
                onTap: onSelected == null ? null : () => onSelected!(i),
              ),
            ),
        ],
      ),
    );
  }
}
