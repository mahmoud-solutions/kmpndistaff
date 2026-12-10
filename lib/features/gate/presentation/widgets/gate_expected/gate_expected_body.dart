import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../domain/entities/gate_visit_entity.dart';
import 'gate_expected_section_widget.dart';

class GateExpectedBody extends StatelessWidget {
  const GateExpectedBody({
    super.key,
    required this.filters,
    required this.upcomingVisits,
    required this.trucks,
    this.onUpcomingPressed,
    this.onUpcomingLongPressed,
    this.onTruckPressed,
  });

  final List<String> filters;
  final List<GateVisitEntity> upcomingVisits;
  final List<GateVisitEntity> trucks;
  final ValueChanged<int>? onUpcomingPressed;
  final ValueChanged<int>? onUpcomingLongPressed;
  final ValueChanged<int>? onTruckPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.gateExpectedTitle.tr(),
            subtitle: LocaleKeys.gateExpectedSubtitle.tr()),
        AppSelectableFilterChipRow(labels: filters),
        GateExpectedSectionWidget(
          title: LocaleKeys.gateExpectedSoonSection.tr(),
          visits: upcomingVisits,
          onVisitPressed: onUpcomingPressed,
          onVisitLongPressed: onUpcomingLongPressed,
        ),
        GateExpectedSectionWidget(
          title: LocaleKeys.gateExpectedTrucksSection.tr(),
          visits: trucks,
          onVisitPressed: onTruckPressed,
        ),
      ],
    );
  }
}
