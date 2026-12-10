import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_fact_data.dart';
import '../../../../../core/widgets/app_fact_list.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../domain/entities/admin_attendance_entity.dart';

class AdminAttendanceBody extends StatelessWidget {
  const AdminAttendanceBody({
    super.key,
    required this.filters,
    required this.facts,
    required this.people,
    this.initialFilterIndex = 0,
    this.onFilterSelected,
  });

  final List<String> filters;
  final List<AppFactData> facts;
  final List<AdminAttendanceEntity> people;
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(child: AppFactList(facts: facts)),
              Gap.h12,
              AppSpacedColumn(
                children: [
                  for (final person in people)
                    AppListRowCard(
                      letter: person.letter,
                      title: person.name,
                      subtitle: person.line,
                      trailing: AppStatusChip(
                        icon: person.isLate
                            ? AppIcons.clockAlert
                            : AppIcons.circleCheck,
                        label: person.isLate
                            ? LocaleKeys.adminAttendanceLate.tr()
                            : LocaleKeys.adminAttendanceOnTimeChip.tr(),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
