import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';
import 'app_filter_chip.dart';

class AppSelectableChipWrap extends StatefulWidget {
  const AppSelectableChipWrap({
    super.key,
    required this.labels,
    this.initialIndex = 0,
    this.onSelected,
    this.isOnCard = false,
    this.isOutlined = false,
  });

  final List<String> labels;
  final int initialIndex;
  final ValueChanged<int>? onSelected;
  final bool isOnCard;
  final bool isOutlined;

  @override
  State<AppSelectableChipWrap> createState() => _AppSelectableChipWrapState();
}

class _AppSelectableChipWrapState extends State<AppSelectableChipWrap> {
  late int _selectedIndex = widget.initialIndex;

  void _select(int index) {
    setState(() => _selectedIndex = index);
    widget.onSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        for (var i = 0; i < widget.labels.length; i++)
          AppFilterChip(
            label: widget.labels[i],
            isSelected: i == _selectedIndex,
            isOnCard: widget.isOnCard,
            isOutlined: widget.isOutlined,
            onTap: () => _select(i),
          ),
      ],
    );
  }
}
