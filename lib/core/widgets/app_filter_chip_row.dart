import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';
import 'app_filter_chip.dart';

class AppFilterChipRow extends StatelessWidget {
  const AppFilterChipRow({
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
    return SizedBox(
      height: AppSizes.chip,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppSpace.screenSide),
        itemCount: labels.length,
        separatorBuilder: (_, __) => Gap.w8,
        itemBuilder: (context, index) => AppFilterChip(
          label: labels[index],
          isSelected: index == selectedIndex,
          isOnCard: isOnCard,
          onTap: onSelected == null ? null : () => onSelected!(index),
        ),
      ),
    );
  }
}
