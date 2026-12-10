import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';
import 'app_choice_data.dart';
import 'app_selection_card.dart';

class AppSelectableSelectionCardList extends StatefulWidget {
  const AppSelectableSelectionCardList({
    super.key,
    required this.options,
    this.initialIndex = 0,
    this.onSelected,
    this.isOnCard = false,
  });

  final List<AppChoiceData> options;
  final int initialIndex;
  final ValueChanged<int>? onSelected;
  final bool isOnCard;

  @override
  State<AppSelectableSelectionCardList> createState() =>
      _AppSelectableSelectionCardListState();
}

class _AppSelectableSelectionCardListState
    extends State<AppSelectableSelectionCardList> {
  late int _selectedIndex = widget.initialIndex;

  void _select(int index) {
    setState(() => _selectedIndex = index);
    widget.onSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.options.length; i++) ...[
          if (i > 0) Gap.h8,
          AppSelectionCard(
            icon: widget.options[i].icon,
            title: widget.options[i].title,
            subtitle: widget.options[i].line,
            isSelected: i == _selectedIndex,
            onTap: () => _select(i),
            isOnCard: widget.isOnCard,
          ),
        ],
      ],
    );
  }
}
