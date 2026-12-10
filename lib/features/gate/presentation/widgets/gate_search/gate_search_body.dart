import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../domain/entities/gate_resident_entity.dart';
import '../../../domain/entities/gate_search_section_entity.dart';
import 'gate_search_results_section_widget.dart';

class GateSearchBody extends StatelessWidget {
  const GateSearchBody(
      {super.key,
      required this.filters,
      required this.sections,
      this.onPersonPressed,
      this.onPersonSelected,
      this.onQueryChanged,
      this.emptyState});

  final List<String> filters;
  final List<GateSearchSectionEntity> sections;
  final VoidCallback? onPersonPressed;
  final ValueChanged<GateResidentEntity>? onPersonSelected;
  final ValueChanged<String>? onQueryChanged;

  /// Shown under the field when there are no sections.
  final Widget? emptyState;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppTextField(
            icon: AppIcons.search,
            hint: LocaleKeys.gateSearchHint.tr(),
            isOnPage: true,
            autofocus: true,
            onChanged: onQueryChanged,
          ),
        ),
        Gap.h16,
        AppSelectableFilterChipRow(labels: filters),
        for (final section in sections)
          GateSearchResultsSectionWidget(
              section: section,
              onPersonPressed: onPersonPressed,
              onPersonSelected: onPersonSelected),
        if (sections.isEmpty && emptyState != null) emptyState!,
      ],
    );
  }
}
