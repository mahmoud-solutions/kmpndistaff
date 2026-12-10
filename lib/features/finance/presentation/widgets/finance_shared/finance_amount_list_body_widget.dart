import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_amount_trailing.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/finance_amount_row_entity.dart';

class FinanceAmountListBodyWidget extends StatelessWidget {
  const FinanceAmountListBodyWidget({
    super.key,
    required this.filters,
    required this.rows,
    this.title,
    this.subtitle,
    this.initialFilterIndex = 0,
    this.onRowPressed,
    this.onFilterSelected,
  });

  final String? title;
  final String? subtitle;
  final List<String> filters;
  final int initialFilterIndex;
  final List<FinanceAmountRowEntity> rows;
  final ValueChanged<FinanceAmountRowEntity>? onRowPressed;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) AppPageHeader(title: title!, subtitle: subtitle),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final row in rows)
                AppListRowCard(
                  icon: row.icon,
                  title: row.title,
                  subtitle: row.line,
                  trailing: AppAmountTrailing(amount: row.amount),
                  onTap: onRowPressed == null ? null : () => onRowPressed!(row),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
