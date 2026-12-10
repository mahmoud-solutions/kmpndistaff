import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/followup_technician_score_entity.dart';
import 'followup_average_widget.dart';

class FollowupByTechnicianBody extends StatelessWidget {
  const FollowupByTechnicianBody(
      {super.key,
      required this.periods,
      required this.technicians,
      this.initialPeriodIndex = 0,
      this.onPeriodSelected});

  final List<String> periods;
  final List<FollowupTechnicianScoreEntity> technicians;
  final int initialPeriodIndex;
  final ValueChanged<int>? onPeriodSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
            labels: periods,
            initialIndex: initialPeriodIndex,
            onSelected: onPeriodSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final technician in technicians)
                AppListRowCard(
                  letter: technician.letter,
                  title: technician.name,
                  subtitle: technician.line,
                  trailing: FollowupAverageWidget(average: technician.average),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
