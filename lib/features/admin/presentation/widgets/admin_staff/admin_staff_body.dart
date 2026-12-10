import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/admin_staff_member_entity.dart';
import 'admin_shift_chip_widget.dart';

class AdminStaffBody extends StatelessWidget {
  const AdminStaffBody({
    super.key,
    required this.subtitle,
    required this.filters,
    required this.members,
    this.onMemberPressed,
    this.onAddPressed,
    this.initialFilterIndex = 0,
    this.onFilterSelected,
  });

  final String subtitle;
  final List<String> filters;
  final List<AdminStaffMemberEntity> members;
  final ValueChanged<AdminStaffMemberEntity>? onMemberPressed;
  final VoidCallback? onAddPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.adminStaffTitle.tr(), subtitle: subtitle),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSpacedColumn(
                children: [
                  for (final member in members)
                    AppListRowCard(
                      letter: member.letter,
                      title: member.name,
                      subtitle: member.role,
                      trailing:
                          AdminShiftChipWidget(isOnShift: member.isOnShift),
                      onTap: onMemberPressed == null
                          ? null
                          : () => onMemberPressed!(member),
                    ),
                ],
              ),
              Gap.h12,
              AppSecondaryButton(
                  label: LocaleKeys.adminStaffAdd.tr(),
                  icon: AppIcons.userPlus,
                  onPressed: onAddPressed),
            ],
          ),
        ),
      ],
    );
  }
}
