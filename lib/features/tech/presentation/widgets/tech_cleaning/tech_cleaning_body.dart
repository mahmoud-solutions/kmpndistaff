import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../core/widgets/app_summary_card.dart';
import '../../../domain/entities/tech_cleaning_item_entity.dart';
import 'tech_cleaning_item_row_widget.dart';

class TechCleaningBody extends StatelessWidget {
  const TechCleaningBody({
    super.key,
    required this.placeName,
    required this.progressLine,
    required this.items,
    this.onItemDone,
  });

  final String placeName;
  final String progressLine;
  final List<TechCleaningItemEntity> items;
  final ValueChanged<int>? onItemDone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(title: placeName, line: progressLine),
          AppSectionHeader(title: LocaleKeys.techCleaningRemaining.tr()),
          AppSpacedColumn(children: [
            for (var index = 0; index < items.length; index++)
              TechCleaningItemRowWidget(
                item: items[index],
                onDone: onItemDone == null ? null : () => onItemDone!(index),
              ),
          ]),
        ],
      ),
    );
  }
}
