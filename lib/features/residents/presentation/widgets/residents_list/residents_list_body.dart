import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../domain/entities/residents_person_entity.dart';

class ResidentsListBody extends StatelessWidget {
  const ResidentsListBody({
    super.key,
    required this.filters,
    required this.residents,
    this.onResidentPressed,
    this.searchController,
    this.onSearchChanged,
    this.initialFilterIndex = 0,
    this.onFilterSelected,
  });

  final List<String> filters;
  final List<ResidentsPersonEntity> residents;
  final ValueChanged<ResidentsPersonEntity>? onResidentPressed;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.residentsListTitle.tr(),
            subtitle: LocaleKeys.residentsListSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppTextField(
              icon: AppIcons.search,
              hint: LocaleKeys.residentsListSearch.tr(),
              controller: searchController,
              onChanged: onSearchChanged,
              isOnPage: true),
        ),
        Gap.h20,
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
              for (final resident in residents)
                AppListRowCard(
                  letter: resident.letter,
                  title: resident.name,
                  subtitle: resident.line,
                  onTap: onResidentPressed == null
                      ? null
                      : () => onResidentPressed!(resident),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
