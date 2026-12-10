import 'package:flutter/widgets.dart';

import 'app_segmented_control.dart';

class AppSelectableSegmentedControl extends StatefulWidget {
  const AppSelectableSegmentedControl({
    super.key,
    required this.labels,
    this.initialIndex = 0,
    this.onSelected,
    this.isOnCard = false,
  });

  final List<String> labels;
  final int initialIndex;
  final ValueChanged<int>? onSelected;
  final bool isOnCard;

  @override
  State<AppSelectableSegmentedControl> createState() =>
      _AppSelectableSegmentedControlState();
}

class _AppSelectableSegmentedControlState
    extends State<AppSelectableSegmentedControl> {
  late int _selectedIndex = widget.initialIndex;

  void _select(int index) {
    setState(() => _selectedIndex = index);
    widget.onSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return AppSegmentedControl(
      labels: widget.labels,
      selectedIndex: _selectedIndex,
      onSelected: _select,
      isOnCard: widget.isOnCard,
    );
  }
}
