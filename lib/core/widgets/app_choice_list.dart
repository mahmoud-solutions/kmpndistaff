import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';
import 'app_choice_data.dart';
import 'app_selection_card.dart';

class AppChoiceList extends StatefulWidget {
  const AppChoiceList(
      {super.key,
      required this.choices,
      this.onChanged,
      this.isOnCard = false});

  final List<AppChoiceData> choices;
  final ValueChanged<int>? onChanged;
  final bool isOnCard;

  @override
  State<AppChoiceList> createState() => _AppChoiceListState();
}

class _AppChoiceListState extends State<AppChoiceList> {
  int _selectedIndex = 0;

  void _select(int index) {
    setState(() => _selectedIndex = index);
    widget.onChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.choices.length; i++) ...[
          if (i > 0) Gap.h8,
          AppSelectionCard(
            icon: widget.choices[i].icon,
            title: widget.choices[i].title,
            subtitle: widget.choices[i].line,
            isSelected: i == _selectedIndex,
            isOnCard: widget.isOnCard,
            onTap: () => _select(i),
          ),
        ],
      ],
    );
  }
}
