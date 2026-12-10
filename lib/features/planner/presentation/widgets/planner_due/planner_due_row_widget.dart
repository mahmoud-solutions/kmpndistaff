import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../domain/entities/planner_task_entity.dart';

class PlannerDueRowWidget extends StatelessWidget {
  const PlannerDueRowWidget(
      {super.key, required this.task, required this.timeLeft, this.onPressed});

  final PlannerTaskEntity task;
  final String timeLeft;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AppListRowCard(
      icon: task.icon,
      title: task.title,
      subtitle: task.line,
      onTap: onPressed ?? () {},
      trailing: SizedBox(
        width: AppSizes.timeLeftColumn,
        child: Text(
          timeLeft,
          textAlign: TextAlign.end,
          style: AppTextStyles.labelStrong.tint(context.palette.text),
        ),
      ),
    );
  }
}
