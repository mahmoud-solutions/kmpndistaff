import 'package:flutter/widgets.dart';

import 'app_filter_chip_row.dart';

class AppSelectableFilterChipRow extends StatefulWidget {
  const AppSelectableFilterChipRow(
      {super.key,
      required this.labels,
      this.initialIndex = 0,
      this.onSelected});

  final List<String> labels;
  final int initialIndex;
  final ValueChanged<int>? onSelected;

  @override
  State<AppSelectableFilterChipRow> createState() =>
      _AppSelectableFilterChipRowState();
}

class _AppSelectableFilterChipRowState
    extends State<AppSelectableFilterChipRow> {
  late int _selectedIndex = widget.initialIndex;

  void _select(int index) {
    setState(() => _selectedIndex = index);
    widget.onSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return AppFilterChipRow(
        labels: widget.labels,
        selectedIndex: _selectedIndex,
        onSelected: _select);
  }
}
