import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/admin_log_entry_entity.dart';
import 'admin_log_time_widget.dart';

class AdminAuditBody extends StatelessWidget {
  const AdminAuditBody({
    super.key,
    required this.filters,
    required this.entries,
    this.initialFilterIndex = 0,
    this.onFilterSelected,
  });

  final List<String> filters;
  final List<AdminLogEntryEntity> entries;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
          labels: filters,
          initialIndex: initialFilterIndex,
          onSelected: onFilterSelected,
        ),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final entry in entries)
                AppListRowCard(
                  icon: entry.icon,
                  title: entry.sentence,
                  subtitle: entry.area,
                  trailing: AdminLogTimeWidget(time: entry.time),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
