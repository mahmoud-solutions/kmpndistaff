import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import 'app_filter_chip.dart';

class AppMultiSelectChipWrap extends StatefulWidget {
  const AppMultiSelectChipWrap({
    super.key,
    required this.labels,
    this.initialSelected = const {},
    this.onChanged,
    this.isOnCard = false,
  });

  final List<String> labels;
  final Set<int> initialSelected;
  final ValueChanged<Set<int>>? onChanged;
  final bool isOnCard;

  @override
  State<AppMultiSelectChipWrap> createState() => _AppMultiSelectChipWrapState();
}

class _AppMultiSelectChipWrapState extends State<AppMultiSelectChipWrap> {
  late final Set<int> _selected = {...widget.initialSelected};

  void _toggle(int index) {
    setState(() => _selected.contains(index)
        ? _selected.remove(index)
        : _selected.add(index));
    widget.onChanged?.call({..._selected});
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
            isSelected: _selected.contains(i),
            icon: _selected.contains(i) ? AppIcons.check : null,
            isOnCard: widget.isOnCard,
            onTap: () => _toggle(i),
          ),
      ],
    );
  }
}
