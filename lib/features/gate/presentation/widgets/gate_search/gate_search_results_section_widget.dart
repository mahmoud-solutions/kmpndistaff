import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../domain/entities/gate_resident_entity.dart';
import '../../../domain/entities/gate_search_section_entity.dart';

class GateSearchResultsSectionWidget extends StatelessWidget {
  const GateSearchResultsSectionWidget(
      {super.key,
      required this.section,
      this.onPersonPressed,
      this.onPersonSelected});

  final GateSearchSectionEntity section;
  final VoidCallback? onPersonPressed;
  final ValueChanged<GateResidentEntity>? onPersonSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(title: section.title),
          for (var i = 0; i < section.people.length; i++) ...[
            if (i > 0) Gap.h8,
            AppListRowCard(
              letter: section.people[i].letter,
              title: section.people[i].name,
              subtitle: section.people[i].line,
              onTap: onPersonSelected != null
                  ? () => onPersonSelected!(section.people[i])
                  : onPersonPressed ?? () {},
            ),
          ],
        ],
      ),
    );
  }
}
