import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../domain/entities/gate_visit_entity.dart';
import '../gate_shared/gate_visit_list_widget.dart';

class GateInsideBody extends StatelessWidget {
  const GateInsideBody({
    super.key,
    required this.totalCount,
    required this.filters,
    required this.visits,
    this.onFilterSelected,
  });

  final int totalCount;
  final List<String> filters;
  final List<GateVisitEntity> visits;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.gateInsideTitle.tr(),
          subtitle: LocaleKeys.gateInsideSubtitle
              .tr(namedArgs: {'count': '$totalCount'}),
        ),
        AppSelectableFilterChipRow(
            labels: filters, onSelected: onFilterSelected),
        Gap.h16,
        GateVisitListWidget(visits: visits),
      ],
    );
  }
}
