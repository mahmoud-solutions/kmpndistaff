import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/security_guard_entity.dart';

class SecurityGuardsListViewWidget extends StatelessWidget {
  const SecurityGuardsListViewWidget(
      {super.key,
      required this.filters,
      required this.guards,
      this.selectedIndex = 0,
      this.onGuardPressed,
      this.onFilterChanged});

  final List<String> filters;
  final List<SecurityGuardEntity> guards;

  /// The chip shown as chosen (the black one).
  final int selectedIndex;
  final ValueChanged<SecurityGuardEntity>? onGuardPressed;
  final ValueChanged<int>? onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: selectedIndex,
            onSelected: onFilterChanged),
        Gap.h12,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final guard in guards)
                AppListRowCard(
                  letter: guard.letter,
                  title: guard.name,
                  subtitle: guard.line,
                  trailing: AppRowTimeTrailing(
                      time: guard.time, isLate: guard.isLate),
                  onTap: onGuardPressed == null
                      ? null
                      : () => onGuardPressed!(guard),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
