import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_spaced_column.dart';

class HelpQuestionsListWidget extends StatelessWidget {
  const HelpQuestionsListWidget(
      {super.key, required this.questions, this.onQuestionPressed});

  final List<String> questions;
  final ValueChanged<int>? onQuestionPressed;

  @override
  Widget build(BuildContext context) {
    return AppSpacedColumn(
      children: [
        for (var i = 0; i < questions.length; i++)
          AppListRowCard(
            icon: AppIcons.circleHelp,
            title: questions[i],
            onTap:
                onQuestionPressed == null ? () {} : () => onQuestionPressed!(i),
          ),
      ],
    );
  }
}
