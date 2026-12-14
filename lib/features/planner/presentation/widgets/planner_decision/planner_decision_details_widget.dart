import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_selectable_chip_wrap.dart';

class PlannerDecisionDetailsWidget extends StatelessWidget {
  const PlannerDecisionDetailsWidget({
    super.key,
    required this.noteLabel,
    this.noteHint,
    this.noteController,
    this.dateLabel,
    this.dateLabels = const [],
    this.dateIndex = 0,
    this.onDateChanged,
  });

  final String noteLabel;
  final String? noteHint;
  final TextEditingController? noteController;
  final String? dateLabel;
  final List<String> dateLabels;
  final int dateIndex;
  final ValueChanged<int>? onDateChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (dateLabel case final label? when dateLabels.isNotEmpty) ...[
            Text(label, style: AppTextStyles.label.tint(palette.textSecondary)),
            Gap.h8,
            AppSelectableChipWrap(
              labels: dateLabels,
              initialIndex: dateIndex,
              onSelected: onDateChanged,
              isOnCard: true,
            ),
            Gap.h16,
          ],
          AppNoteField(
            label: noteLabel,
            hint: noteHint,
            controller: noteController,
            isOnCard: true,
          ),
        ],
      ),
    );
  }
}
