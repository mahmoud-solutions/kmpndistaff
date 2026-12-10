import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_selection_card.dart';
import '../../../domain/entities/break_type_entity.dart';

class BreakTimeTypesListWidget extends StatelessWidget {
  const BreakTimeTypesListWidget(
      {super.key,
      required this.types,
      required this.selectedIndex,
      this.onSelected});

  final List<BreakTypeEntity> types;
  final int selectedIndex;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < types.length; i++) ...[
          if (i > 0) Gap.h8,
          AppSelectionCard(
            icon: types[i].icon,
            title: types[i].title,
            subtitle: types[i].length,
            isSelected: i == selectedIndex,
            onTap: onSelected == null ? null : () => onSelected!(i),
          ),
        ],
      ],
    );
  }
}
