import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/planner_task_entity.dart';

class PlannerRecurringBody extends StatelessWidget {
  const PlannerRecurringBody(
      {super.key, required this.items, this.onItemPressed});

  final List<PlannerTaskEntity> items;
  final ValueChanged<PlannerTaskEntity>? onItemPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppSpacedColumn(
        children: [
          for (final item in items)
            AppListRowCard(
              icon: item.icon,
              title: item.title,
              subtitle: item.line,
              onTap: onItemPressed == null ? () {} : () => onItemPressed!(item),
            ),
        ],
      ),
    );
  }
}
