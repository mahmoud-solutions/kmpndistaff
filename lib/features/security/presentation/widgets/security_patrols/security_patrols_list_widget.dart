import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/widgets/app_ink_chip.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/security_patrol_entity.dart';

class SecurityPatrolsListWidget extends StatelessWidget {
  const SecurityPatrolsListWidget(
      {super.key, required this.patrols, this.onPatrolPressed});

  final List<SecurityPatrolEntity> patrols;
  final ValueChanged<SecurityPatrolEntity>? onPatrolPressed;

  @override
  Widget build(BuildContext context) {
    return AppSpacedColumn(
      children: [
        for (final patrol in patrols)
          AppListRowCard(
            icon: patrol.icon,
            title: patrol.title,
            subtitle: patrol.line,
            trailing: patrol.progressLabel != null
                ? AppInkChip(label: patrol.progressLabel!)
                : AppRowTimeTrailing(time: formatClock(patrol.time ?? '')),
            onTap:
                onPatrolPressed == null ? null : () => onPatrolPressed!(patrol),
          ),
      ],
    );
  }
}
