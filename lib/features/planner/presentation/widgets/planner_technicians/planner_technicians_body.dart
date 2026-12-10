import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../domain/entities/planner_technician_entity.dart';

class PlannerTechniciansBody extends StatelessWidget {
  const PlannerTechniciansBody(
      {super.key,
      required this.filters,
      this.onFilterChanged,
      required this.technicians});

  final List<String> filters;
  final ValueChanged<int>? onFilterChanged;
  final List<PlannerTechnicianEntity> technicians;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.plannerTechniciansTitle.tr(),
          subtitle: LocaleKeys.plannerTechniciansSubtitle.tr(),
        ),
        AppSelectableFilterChipRow(
            labels: filters, onSelected: onFilterChanged),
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
                  trailing: AppStatusChip(
                      icon: technician.statusIcon,
                      label: technician.statusLabel),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
